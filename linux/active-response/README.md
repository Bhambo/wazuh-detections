# Respuesta activa — bloqueo de IP atacante (Linux)

Cuando el SOC detecta un ataque de fuerza bruta SSH, no solo avisa: **bloquea la IP atacante
con nftables** en el propio objetivo y la suelta al expirar el tiempo.

## Cómo funciona

1. El atacante lanza fuerza bruta SSH contra el servidor.
2. Las reglas **110010** (fuerza bruta) y **110011** (credencial comprometida) saltan en el SOC.
3. El manager ordena la respuesta activa al agente del objetivo (`location: local`).
4. `ssh-block.sh` mete la IP en un set nftables con `timeout` → los paquetes se descartan.
5. Al expirar el tiempo, la IP se quita sola.

Verificado de punta a punta: tras el ataque, la IP aparece `BLOQUEADA` en `active-responses.log`
y las siguientes conexiones del atacante caen (timeout, no "connection refused").

## Lista blanca

El script **nunca** bloquea la infraestructura propia ni la red de gestión. Sin esto, un falso
positivo podría expulsar al propio SOC o al administrador.

Configurable por variables de entorno:
- `WHITELIST` — IPs que nunca se bloquean (separadas por espacio).
- `MGMT_NET` — prefijo de red de gestión (ejemplo: `192.168.1`).

## Instalación

| Pieza | Dónde |
|---|---|
| `ssh-block.sh` | `/var/ossec/active-response/bin/` del agente (root, 750) **y** del manager |
| Bloque `<command>` + `<active-response>` | `ossec.conf` del manager |

```xml
<command>
  <name>ssh-block</name>
  <executable>ssh-block.sh</executable>
  <timeout_allowed>yes</timeout_allowed>
</command>

<active-response>
  <command>ssh-block</command>
  <location>local</location>
  <rules_id>110010,110011</rules_id>
  <timeout>3600</timeout>
</active-response>
```

## Lecciones aprendidas

- El script parsea el JSON de la alerta con `grep`/`sed`, no con Python del framework de Wazuh:
  los agentes no traen ese Python, solo el manager. Si usas `python` el AR falla en silencio.
- Si la red de gestión cae dentro del rango de la lista blanca de Wazuh (`white_list` global en
  `ossec.conf`, por defecto incluye subredes RFC 1918), Wazuh **descarta** la orden de AR antes
  de que llegue al agente. Revisa esa lista si tu atacante y tu SOC están en la misma subred privada.
