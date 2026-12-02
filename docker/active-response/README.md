# Docker — respuesta activa

## `docker-kill.sh`

Mata y elimina el contenedor malicioso identificado en la alerta.

### Instalación

1. Copiar al manager y al agente:

```bash
cp docker-kill.sh /var/ossec/active-response/bin/
chmod 750 /var/ossec/active-response/bin/docker-kill.sh
chown root:wazuh /var/ossec/active-response/bin/docker-kill.sh
```

2. Añadir a `ossec.conf` del manager:

```xml
<command>
  <name>docker-kill</name>
  <executable>docker-kill.sh</executable>
  <timeout_allowed>no</timeout_allowed>
</command>

<active-response>
  <command>docker-kill</command>
  <location>local</location>
  <rules_id>110300,110302,110303,110304,110312,110314</rules_id>
</active-response>
```

### Variables de entorno

| Variable | Default | Descripción |
|---|---|---|
| `WHITELIST` | _(vacío)_ | Nombres de contenedores que nunca se matan (separados por espacio) |

### Límites honestos

- Extrae el ID del contenedor por regex del `full_log`. Si el log no incluye el ID, no actúa.
- Solo funciona si el agente Wazuh tiene acceso al socket de Docker.
- No previene que el atacante relance el contenedor — complementar con monitoreo continuo.
