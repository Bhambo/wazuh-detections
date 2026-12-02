# Linux — detecciones y respuesta activa

12 reglas de detección en 2 archivos. 7 verificadas con ataques reales, 5 escritas pendientes.

## Reglas Wazuh (`rules/`)

| Archivo | Cobertura | Reglas | IDs |
|---|---|---|---|
| `bhambotech_linux.xml` | Fuerza bruta SSH + credencial comprometida | 2 | 110010-110011 |
| `bhambotech_linux_privesc.xml` | Escalada, persistencia, evasión, ejecución | 10 | 110200-110209 |

### Reglas verificadas (✅ ataque real → alerta)

| ID | Nivel | Técnica MITRE | Qué detecta |
|---|---|---|---|
| 110010 | 10 | T1110 | Fuerza bruta SSH (5 fallos en 90 s) |
| 110011 | 12 | T1110 | Login correcto tras fuerza bruta = credencial comprometida |
| 110202 | 10 | T1136.001 | Creación de usuario local |
| 110203 | 14 | T1098 | Usuario añadido a grupo privilegiado (sudo/wheel) |
| 110205 | 10 | T1222.002 | chmod 777 o SUID/SGID en fichero |
| 110206 | 14 | T1070.002 | Borrado/truncado de logs del sistema |
| 110209 | 10 | T1046 | Herramienta de escaneo de red (nmap/masscan) |

### Reglas escritas, pendientes de verificación (🔶)

| ID | Nivel | Técnica MITRE | Qué detecta |
|---|---|---|---|
| 110200 | 14 | T1548.003 | Modificación de /etc/sudoers |
| 110201 | 10 | T1053.003 | Crontab/cron modificado |
| 110204 | 12 | T1547.006 | Módulo de kernel cargado (insmod/modprobe) |
| 110207 | 14 | T1059.004 | Reverse shell (bash -i, nc -e, python pty) |
| 110208 | 12 | T1105 | wget/curl a /tmp o pipe a bash/sh |

## Respuesta activa (`active-response/`)

**`ssh-block.sh`** — bloquea la IP atacante con nftables (timeout auto, lista blanca configurable).
Verificado en vivo: tras fuerza bruta, la IP aparece `BLOQUEADA` y las conexiones caen.
Detalle en su [README](active-response/README.md).
