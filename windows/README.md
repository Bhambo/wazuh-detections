# Windows — detecciones y respuesta activa

## Reglas Wazuh (`rules/`)

| ID | Nivel | Técnica MITRE | Qué detecta | Telemetría necesaria |
|---|---|---|---|---|
| 110020 | 12 | T1059.001, T1027 | PowerShell con comando codificado en base64 | Sysmon Event 1 |
| 110021 | 10 | T1053.005 | Creación de tarea programada (`schtasks /create`) | Sysmon Event 1 |
| 110030 | 14 | T1003.001 | Volcado de LSASS con `comsvcs.dll MiniDump` | Sysmon Event 1 |
| 110031 | 14 | T1003.001 | Acceso a memoria de LSASS (cualquier herramienta) | Sysmon Event 10 |
| 110032 | 14 | T1003.002 | Volcado del registro SAM/SECURITY con `reg.exe` | Sysmon Event 1 |

## Respuesta activa (`active-response/`)

**`lsass-dump-response`** — mata el proceso que vuelca LSASS y destruye el `.dmp` antes de que el
atacante pueda exfiltrarlo, dejando constancia forense (SHA256 + tamaño). Detalle en su
[README](active-response/README.md).

## Script de validación (`attacks/`)

**`cred-access.ps1`** — reproduce la cadena completa (desactivar Defender → volcar LSASS → volcar SAM)
con binarios nativos (living off the land). Sirve para confirmar que las reglas saltan y la respuesta
activa actúa. **Solo para laboratorios aislados.**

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
