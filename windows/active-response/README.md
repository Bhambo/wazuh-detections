# Respuesta activa — volcado de LSASS (Windows)

Cuando un atacante vuelca la memoria de **LSASS** para robar credenciales, el SOC no se limita a avisar:
mata la herramienta y **destruye el archivo de volcado antes de que salga de la máquina**.

## Qué lo dispara

Las reglas **110030** (volcado con `rundll32 comsvcs.dll MiniDump`) y **110031** (acceso a la memoria de
LSASS con permisos de volcado, con cualquier herramienta) disparan esta respuesta. Ante el ataque real:

```
rundll32.exe C:\Windows\System32\comsvcs.dll MiniDump <pid-lsass> <ruta>\lsass.dmp full
```

## Qué hace `lsass-dump-response.ps1`

1. **Mata el proceso** que ha lanzado el volcado (PID extraído de la alerta) y barre cualquier
   `rundll32.exe` que siga usando `comsvcs + MiniDump`.
2. **Localiza el `.dmp`** en la línea de comandos y, antes de borrarlo, registra su **SHA256 y tamaño**
   (rastro forense: queda constancia de qué se destruyó).
3. **Destruye el volcado**, negándole al atacante las credenciales (texto/hashes) que contenía.

Todo queda en `active-responses.log` del agente:

```
lsass-dump-response: DISPARO (volcado LSASS) pid=2844 cmd="...comsvcs.dll MiniDump 636 ...\lsass.dmp full"
lsass-dump-response: proceso 2844 terminado
lsass-dump-response: VOLCADO hallado: C:\Users\Public\lsass.dmp  sha256=94365A03...  bytes=45802193  -> destruyendo
lsass-dump-response: VOLCADO destruido: C:\Users\Public\lsass.dmp
```

## Cómo se instala

| Pieza | Dónde |
|---|---|
| `lsass-dump-response.cmd` + `lsass-dump-response.ps1` | `C:\Program Files (x86)\ossec-agent\active-response\bin\` del agente **y** `/var/ossec/active-response/bin/` del manager |
| Bloque `<command>` + `<active-response>` | `ossec.conf` del manager (ver abajo) |

```xml
<command>
  <name>lsass-dump-response</name>
  <executable>lsass-dump-response.cmd</executable>
  <timeout_allowed>no</timeout_allowed>
</command>

<active-response>
  <command>lsass-dump-response</command>
  <location>local</location>
  <rules_id>110030,110031</rules_id>
</active-response>
```

Wazuh entrega la alerta como **JSON por stdin**; el `.cmd` sólo reenvía ese stdin a PowerShell, que es
quien actúa. No hace falta compilar nada.

## Lecciones aprendidas (valen para cualquier SOC)

- **El ejecutable de la respuesta debe existir también en el `bin/` del manager**, no sólo en el del
  agente: si falta en el manager, Wazuh ni siquiera genera el `ar.conf` con el comando.
- En Windows la respuesta es un `.cmd` que llama a `.ps1`: `CreateProcess` no ejecuta `.ps1` directamente.
- Reiniciar el manager repetidamente rompe temporalmente el canal de respuesta activa con el agente
  (el agente marca "Setting lock" al perder conexión). Hay que dejarlo asentar antes de dar por
  fallida una respuesta.
- La ruta del volcado se saca de la propia línea de comandos del ataque: la herramienta del atacante
  revela dónde deja el botín.

## Límites honestos

- Es una red de contención, no una garantía: un atacante que vuelque LSASS por una API que no toque
  `comsvcs`/`rundll32` y con un `GrantedAccess` fuera de la lista no dispararía 110030/110031. Por eso
  la detección se complementa con EDR y con el endurecimiento de LSASS (RunAsPPL, Credential Guard).
- La respuesta destruye el `.dmp` conocido; si el atacante ya lo copió en el mismo instante, el hash
  forense registrado permite saber exactamente qué se filtró.
