# Windows — detecciones y respuesta activa

38 reglas de detección en 7 archivos, organizadas por táctica MITRE ATT&CK.
14 verificadas con ataques reales, 24 escritas y pendientes de verificación completa.
Catálogo de las 100 técnicas objetivo en [CATALOG.md](CATALOG.md).

## Reglas Wazuh (`rules/`)

| Archivo | Táctica | Reglas | IDs |
|---|---|---|---|
| `bhambotech_windows.xml` | Credenciales + base | 6 | 110020-110032 |
| `bhambotech_execution.xml` | Ejecución (TA0002) | 9 | 110040-110048 |
| `bhambotech_evasion.xml` | Evasión (TA0005) | 9 | 110060-110068 |
| `bhambotech_persistence.xml` | Persistencia (TA0003) | 6 | 110080-110085 |
| `bhambotech_privesc.xml` | Escalada (TA0004) | 3 | 110100-110102 |
| `bhambotech_discovery.xml` | Descubrimiento (TA0007) | 3 | 110120-110122 |
| `bhambotech_impact.xml` | Impacto (TA0040) | 5 | 110140-110144 |

### Reglas verificadas (✅ ataque real → alerta)

| ID | Nivel | Técnica MITRE | Qué detecta |
|---|---|---|---|
| 110020 | 12 | T1059.001, T1027 | PowerShell con comando codificado en base64 |
| 110021 | 10 | T1053.005 | Creación de tarea programada (`schtasks /create`) |
| 110030 | 14 | T1003.001 | Volcado de LSASS con `comsvcs.dll MiniDump` |
| 110031 | 14 | T1003.001 | Acceso a memoria de LSASS (cualquier herramienta) |
| 110040 | 12 | T1059.001 | PowerShell download cradle |
| 110041 | 8 | T1059.003 | cmd.exe cadena de reconocimiento |
| 110044 | 12 | T1218.005 | mshta.exe ejecutando contenido |
| 110045 | 12 | T1218.010 | regsvr32 Squiblydoo |
| 110047 | 12 | T1127.001 | MSBuild compilando payload |
| 110048 | 10 | T1218.007 | msiexec instalando paquete remoto |
| 110060 | 14 | T1562.001 | Desactivación de Defender |
| 110061 | 12 | T1562.001 | Exclusión añadida a Defender |
| 110062 | 14 | T1070.001 | Limpieza del log de eventos |
| 110064 | 10 | T1140 | certutil decode |

## Respuesta activa (`active-response/`)

**`lsass-dump-response`** — mata el proceso que vuelca LSASS y destruye el `.dmp` antes de que el
atacante pueda exfiltrarlo, dejando constancia forense (SHA256 + tamaño). Detalle en su
[README](active-response/README.md).

## Scripts de validación (`attacks/`)

| Script | Técnicas | MITRE |
|---|---|---|
| `cred-access.ps1` | Desactivar Defender + volcar LSASS + volcar SAM | T1562.001, T1003.001, T1003.002 |
| `evasion.ps1` | Defender off/exclusión, wevtutil, firewall, certutil | T1562.001, T1070.001, T1562.004, T1140, T1105 |
| `persistence.ps1` | Run key, servicio, IFEO, Winlogon, BITS | T1547.001, T1543.003, T1546.012, T1547.004, T1197 |
| `discovery.ps1` | Ráfaga de reconocimiento (8+ herramientas) | T1082, T1016, T1033, T1518.001 |
| `impact.ps1` | Shadow copies, bcdedit, servicios, compresión | T1490, T1489, T1560.001 |

**Solo para laboratorios aislados.**

## Requisitos de telemetría

- **Sysmon** con la config de SwiftOnSecurity (o equivalente).
- **Event 10 (ProcessAccess)** habilitado para `TargetImage` = `lsass.exe` — sin esto, la regla 110031
  no dispara. Añade a tu `sysmonconfig.xml`:

```xml
<ProcessAccess onmatch="include">
  <Rule name="LSASS_access" groupRelation="or">
    <TargetImage condition="end with">\lsass.exe</TargetImage>
  </Rule>
</ProcessAccess>
```
