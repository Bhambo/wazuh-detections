# Catálogo de técnicas Windows (100 técnicas MITRE ATT&CK)

Cada técnica se ejecuta en un Windows Server 2022 aislado, se recoge la telemetría y se escribe
la regla. Estado: ✅ regla verificada (el ataque real dispara la alerta) · 🔶 regla escrita, pendiente
de verificación completa · ⬜ pendiente.

**Telemetría:** Sysmon (SwiftOnSecurity + Event 10 para LSASS), PowerShell ScriptBlock (4104),
eventos de Seguridad (auditoría avanzada), Defender Operational. Todo llega al SOC por agente Wazuh.

---

## TA0002 · Ejecución

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W001 | T1059.001 | PowerShell con `-EncodedCommand` | 110020 | ✅ |
| W002 | T1059.001 | PowerShell download cradle (`DownloadString`/`IEX`) | 110040 | ✅ |
| W003 | T1059.003 | cmd.exe cadena de reconocimiento (`whoami & net & ...`) | 110041 | ✅ |
| W004 | T1059.005 | VBScript/WScript ejecutando payload | 110042 | 🔶 |
| W005 | T1059.007 | JavaScript vía mshta/wscript | 110044 | ✅ |
| W006 | T1047 | WMI ejecución de proceso (`wmic process call create`) | 110043 | 🔶 |
| W007 | T1053.005 | Tarea programada (`schtasks /create`) | 110021 | ✅ |
| W008 | T1218.005 | mshta.exe ejecutando HTA/VBScript | 110044 | ✅ |
| W009 | T1218.010 | regsvr32 Squiblydoo (scrobj.dll) | 110045 | ✅ |
| W010 | T1218.011 | rundll32 ejecutando JavaScript/payload | 110046 | 🔶 |
| W011 | T1127.001 | MSBuild compilando payload inline | 110047 | ✅ |
| W012 | T1218.007 | msiexec instalando paquete remoto | 110048 | ✅ |

## TA0003 · Persistencia

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W013 | T1547.001 | Clave Run/RunOnce en el registro | 110080 | 🔶 |
| W014 | T1547.001 | Carpeta de Inicio con .lnk/.exe | — | ⬜ |
| W015 | T1053.005 | Tarea programada oculta (SYSTEM) | 110021 | ✅ |
| W016 | T1543.003 | Servicio nuevo (`sc create`) | 110081 | 🔶 |
| W017 | T1546.003 | Suscripción WMI permanente | — | ⬜ |
| W018 | T1546.001 | Secuestro de asociación de extensión | — | ⬜ |
| W019 | T1546.008 | Accessibility backdoor (sethc/utilman) | 110082 | 🔶 |
| W020 | T1546.012 | IFEO Debugger | 110083 | 🔶 |
| W021 | T1547.004 | Winlogon Shell/Userinit alterado | 110084 | 🔶 |
| W022 | T1137.006 | Add-in/plantilla de Office | — | ⬜ [Office] |
| W023 | T1197 | BITS job de persistencia/descarga | 110085 | 🔶 |
| W024 | T1505.003 | Web shell en IIS | — | ⬜ [IIS] |

## TA0004 · Escalada de privilegios

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W025 | T1548.002 | Bypass UAC (fodhelper) — registro | 110100 | 🔶 |
| W026 | T1548.002 | Bypass UAC (binario auto-elevación) | 110101 | 🔶 |
| W027 | T1134.001 | Token impersonation | — | ⬜ |
| W028 | T1134.002 | Crear proceso con token robado | — | ⬜ |
| W029 | T1574.009 | Ruta de servicio sin comillas | — | ⬜ |
| W030 | T1055 | Inyección (CreateRemoteThread) | 110102 | 🔶 |
| W031 | T1055.012 | Process Hollowing | — | ⬜ |
| W032 | T1053.005 | Tarea programada como SYSTEM | 110021 | ✅ |
| W033 | T1546.008 | Sticky keys SYSTEM en login | 110082 | 🔶 |
| W034 | T1574.002 | DLL side-loading | — | ⬜ |

## TA0005 · Evasión de defensas

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W035 | T1562.001 | Desactivar Defender (`Set-MpPreference`) | 110060 | ✅ |
| W036 | T1562.001 | Exclusión en Defender (`Add-MpPreference`) | 110061 | ✅ |
| W037 | T1070.001 | Limpiar log de eventos (`wevtutil cl`) | 110062 | ✅ |
| W038 | T1562.004 | Desactivar firewall (`netsh advfirewall off`) | 110063 | 🔶 |
| W039 | T1070.004 | Borrado de ficheros / `cipher /w` | — | ⬜ |
| W040 | T1027 | Payload codificado (base64) | 110020 | ✅ |
| W041 | T1140 | certutil decode | 110064 | ✅ |
| W042 | T1105 | certutil download (`-urlcache`) | 110065 | 🔶 |
| W043 | T1112 | Modificación de registro para evasión | — | ⬜ |
| W044 | T1218.011 | Proxy de ejecución con rundll32 | 110046 | 🔶 |
| W045 | T1055.002 | AMSI bypass en PowerShell | — | ⬜ |
| W046 | T1562.006 | Desactivar ETW/ScriptBlock logging | — | ⬜ |
| W047 | T1070.006 | Timestomp (alterar MACE) | 110068 | 🔶 |
| W048 | T1036.003 | Binario renombrado (masquerading) | 110067 | 🔶 |
| W049 | T1218.004 | InstallUtil como proxy | 110066 | 🔶 |
| W050 | T1216 | Script firmado de confianza | — | ⬜ |

## TA0006 · Acceso a credenciales

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W051 | T1003.001 | Volcado de LSASS (comsvcs.dll) | 110030 | ✅ + respuesta activa |
| W052 | T1003.001 | Volcado de LSASS (procdump/Task Manager) | 110031 | ✅ (agnóstica) |
| W053 | T1003.001 | Mimikatz sekurlsa::logonpasswords | 110031 | ✅ (agnóstica) |
| W054 | T1003.002 | Volcado SAM (`reg save`) | 110032 | 🔶 |
| W055 | T1003.003 | Copia de NTDS.dit | — | ⬜ [AD] |
| W056 | T1552.001 | Credenciales en ficheros | — | ⬜ |
| W057 | T1552.002 | Credenciales en el registro | — | ⬜ |
| W058 | T1555 | Credential Manager/bóveda | — | ⬜ |
| W059 | T1558.003 | Kerberoasting | — | ⬜ [AD] |
| W060 | T1110 | Password spraying local | — | ⬜ |
| W061 | T1056.001 | Keylogging | — | ⬜ |
| W062 | T1003.005 | Caché de credenciales (cmdkey) | — | ⬜ |

## TA0007 · Descubrimiento

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W063-074 | Varios | Herramientas individuales de recon | 110120 | 🔶 (base) |
| — | — | Ráfaga de reconocimiento (≥4 en 60 s) | 110121 | 🔶 |
| W069 | T1518.001 | Software de seguridad instalado | 110122 | 🔶 |
| W075 | T1482 | Confianzas de dominio | — | ⬜ [AD] |

## TA0008 · Movimiento lateral

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W076-081 | Varios | SMB/RDP/WinRM/WMI/PtH | — | ⬜ (requiere 2 hosts) |

## TA0009-TA0011 · Recolección / C2 / Exfiltración / Impacto

| # | MITRE | Técnica | Regla | Estado |
|---|---|---|---|---|
| W082 | T1005 | Datos del sistema local | — | ⬜ |
| W083 | T1560.001 | Compresión para exfiltrar | 110143 | 🔶 |
| W084-086 | Varios | Captura pantalla/portapapeles/auto | — | ⬜ |
| W087 | T1105 | Descarga con bitsadmin/curl/wget | 110144 | 🔶 |
| W088-092 | Varios | C2 (HTTP, puerto no estándar, túnel) | — | ⬜ (requiere Suricata) |
| W093-094 | Varios | Exfiltración por canal alternativo/C2 | — | ⬜ |
| W095 | T1486 | Ransomware simulado | — | ⬜ |
| W096 | T1490 | Borrado de copias de sombra | 110140 | 🔶 |
| W097 | T1489 | Parar servicios | 110141 | 🔶 |
| W098 | T1529 | Apagado/reinicio forzado | 110142 | 🔶 |
| W099-100 | Varios | Desfiguración/agotamiento | — | ⬜ |

---

## Resumen

| Estado | Reglas |
|---|---|
| ✅ Verificadas (ataque real → alerta) | 110020, 110021, 110030, 110031, 110040, 110041, 110044, 110045, 110047, 110048, 110060, 110061, 110062, 110064 → **14 reglas** |
| 🔶 Escritas, pendientes de verificación | 110042, 110043, 110046, 110063, 110065, 110066, 110067, 110068, 110080-085, 110100-102, 110120-122, 110140-144 → **24 reglas** |
| ⬜ Pendientes (sin regla aún) | Resto del catálogo |
| **Total reglas escritas** | **38** |
