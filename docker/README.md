# Docker — detecciones y respuesta activa

15 reglas de detección en 1 archivo. Pendientes de verificación (requieren entorno Docker en el lab).

## Reglas Wazuh (`rules/`)

| Archivo | Cobertura | Reglas | IDs |
|---|---|---|---|
| `bhambotech_docker.xml` | Escape, minería, privilegios, socket, imágenes, API | 15 | 110300-110314 |

### Reglas escritas, pendientes de verificación (🔶)

| ID | Nivel | Técnica MITRE | Qué detecta |
|---|---|---|---|
| 110300 | 14 | T1610 | Contenedor con --privileged |
| 110301 | 12 | T1610 | Contenedor con --pid=host o --network=host |
| 110302 | 14 | T1611 | Socket de Docker montado en contenedor |
| 110303 | 14 | T1611 | Escape con nsenter/chroot a /host |
| 110304 | 14 | T1496 | Proceso de minería de criptomonedas |
| 110305 | 10 | T1525 | Imagen de registro no estándar |
| 110306 | 12 | T1612 | Capabilities peligrosas (SYS_ADMIN/SYS_PTRACE) |
| 110307 | 10 | T1053.007 | Contenedor programado en cron |
| 110308 | 10 | T1070 | Eliminación forzada de contenedores/imágenes |
| 110309 | 14 | T1552 | Montaje de volúmenes sensibles (shadow/ssh) |
| 110310 | 10 | T1046 | Escaneo de red desde contenedor |
| 110311 | 10 | T1105 | Descarga sospechosa dentro de contenedor |
| 110312 | 14 | T1133 | API Docker expuesta en TCP |
| 110313 | 14 | T1059.004 | Reverse shell desde contenedor |
| 110314 | 14 | T1610 | Raíz del host montada en contenedor |

## Respuesta activa (`active-response/`)

**`docker-kill.sh`** — mata y elimina el contenedor malicioso identificado en la alerta.
Whitelist configurable por variable de entorno. Detalle en su [README](active-response/README.md).

## Script de validación (`attacks/`)

**`docker-attacks.sh`** — reproduce las técnicas (contenedor privilegiado, socket mount, capabilities,
volúmenes sensibles, etc.) para verificar que las alertas saltan. **Solo en laboratorio aislado.**

## Telemetría necesaria

- Logs de Docker (journald o syslog) llegando al agente Wazuh.
- Configurar en `ossec.conf` del agente:

```xml
<localfile>
  <log_format>syslog</log_format>
  <location>/var/log/syslog</location>
</localfile>
```

O para journald:

```xml
<localfile>
  <log_format>journald</log_format>
  <location>journald</location>
  <filter_type>content</filter_type>
  <filter_value>dockerd</filter_value>
</localfile>
```
