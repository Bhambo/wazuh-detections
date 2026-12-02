# Linux — detecciones y respuesta activa

## Reglas Wazuh (`rules/`)

| ID | Nivel | Técnica MITRE | Qué detecta | Telemetría necesaria |
|---|---|---|---|---|
| 110010 | 10 | T1110 | Fuerza bruta SSH (5 fallos en 90 s) | Syslog (sshd) |
| 110011 | 12 | T1110 | Login correcto tras fuerza bruta = credencial comprometida | Syslog (sshd) |

La 110011 es la alerta de alta fidelidad: no es "alguien lo intenta", es "alguien ha entrado".

## Respuesta activa (`active-response/`)

**`ssh-block.sh`** — bloquea la IP atacante con nftables (timeout auto, lista blanca configurable).
Detalle en su [README](active-response/README.md).
