# Respuesta activa de Wazuh ante un volcado de LSASS (reglas 110030 / 110031).
# No se limita a avisar: mata el proceso que vuelca la memoria y DESTRUYE el archivo .dmp
# con las credenciales antes de que el atacante pueda exfiltrarlo. Deja rastro forense (hash + tamaño).
#
# Wazuh entrega la alerta como JSON por stdin. Se actúa sólo en la acción "add".
# Se instala en el AGENTE:  C:\Program Files (x86)\ossec-agent\active-response\bin\
# El .cmd que lo acompaña es el que Wazuh ejecuta (CreateProcess no lanza .ps1 directamente).
$ErrorActionPreference = "SilentlyContinue"
$log = "C:\Program Files (x86)\ossec-agent\active-response\active-responses.log"
function Log($m) { "$([DateTime]::UtcNow.ToString('o')) lsass-dump-response: $m" | Out-File -FilePath $log -Append -Encoding ascii }

$raw = [Console]::In.ReadToEnd()
try { $j = $raw | ConvertFrom-Json } catch { Log "entrada JSON invalida"; exit 1 }
if ($j.command -ne "add") { exit 0 }

$ev   = $j.parameters.alert.data.win.eventdata
$cmd  = [string]$ev.commandLine
$dpid = $ev.processId
Log "DISPARO (volcado LSASS) pid=$dpid cmd=$cmd"

# 1) Matar el proceso que ha lanzado el volcado, si sigue vivo.
if ($dpid) {
  try { Stop-Process -Id ([int]$dpid) -Force; Log "proceso $dpid terminado" } catch { Log "pid $dpid ya no existe" }
}

# 2) Matar cualquier rundll32 que esté usando comsvcs+MiniDump (barrido por si hay varios).
Get-CimInstance Win32_Process -Filter "Name='rundll32.exe'" |
  Where-Object { $_.CommandLine -match '(?i)comsvcs.{0,24}minidump' } |
  ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force; Log "rundll32 extra $($_.ProcessId) terminado" } catch {} }

# 3) Localizar el volcado en la linea de comandos ( ... MiniDump <pid> <ruta> full ) y destruirlo.
$dump = $null
if ($cmd -match '(?i)minidump\s+\d+\s+("?)([^"]+\.dmp)\1') { $dump = $matches[2] }
if ($dump -and (Test-Path -LiteralPath $dump)) {
  $h  = (Get-FileHash -LiteralPath $dump -Algorithm SHA256).Hash
  $sz = (Get-Item -LiteralPath $dump).Length
  Log "VOLCADO hallado: $dump  sha256=$h  bytes=$sz  -> destruyendo"
  Remove-Item -LiteralPath $dump -Force
  if (-not (Test-Path -LiteralPath $dump)) { Log "VOLCADO destruido: $dump" } else { Log "NO se pudo borrar: $dump" }
} else {
  Log "no se localizo el .dmp en la linea de comandos (ruta=$dump)"
}
exit 0
