# ============================================================================
#  USO AUTORIZADO Y EDUCATIVO ÚNICAMENTE — laboratorio aislado.
#  Ráfaga de reconocimiento en Windows (simula enumeración post-acceso).
#  MITRE: T1082, T1016, T1033, T1049, T1057, T1518.001
# ============================================================================
$ErrorActionPreference = "Continue"

Write-Output "== ráfaga de reconocimiento (8 herramientas en <30s)"
whoami /all
net user
net localgroup administrators
ipconfig /all
systeminfo
tasklist /svc
netstat -ano
arp -a
route print
sc query state=all | Select-Object -First 30

Write-Output "== T1518.001: consulta de software de seguridad"
Get-MpComputerStatus | Select-Object AMRunningMode, RealTimeProtectionEnabled
wmic /namespace:\\root\SecurityCenter2 path AntivirusProduct get displayName,productState 2>$null

Write-Output "FIN-DISCOVERY"
