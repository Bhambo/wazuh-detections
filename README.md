# wazuh-detections

Reglas de detección y scripts de respuesta activa para **Wazuh**, organizadas por plataforma.
Cada regla ha sido **probada ejecutando la técnica real** contra un sistema aislado y verificando
que la alerta salta y (donde aplica) que la respuesta automática actúa.

No es una colección de firmas copiadas de un blog. Es un producto de ingeniería de detección:
ataque real → telemetría → regla → respuesta → verificación.

---

## Plataformas

| Plataforma | Reglas | Respuesta activa | Detalle |
|---|---|---|---|
| **Windows** | 5 reglas Wazuh (Sysmon) | Destruye volcados de LSASS en tiempo real | [windows/](windows/) |
| **Linux** | 2 reglas Wazuh (SSH) | Bloqueo de IP con nftables | [linux/](linux/) |
| **Web** | 5 reglas Suricata | — | [web/](web/) |

## Cobertura MITRE ATT&CK

| ID | Técnica | Plataforma | Detección | Respuesta |
|---|---|---|---|---|
| T1003.001 | OS Credential Dumping: LSASS Memory | Windows | ✅ 110030 + 110031 | ✅ mata proceso + destruye dump |
| T1003.002 | OS Credential Dumping: SAM | Windows | ✅ 110032 | — |
| T1059.001 | PowerShell (encoded command) | Windows | ✅ 110020 | — |
| T1053.005 | Scheduled Task | Windows | ✅ 110021 | — |
| T1110 | Brute Force (SSH) | Linux | ✅ 110010 + 110011 | ✅ bloqueo IP nftables |
| T1190 | Exploit Public-Facing App (SQLi, traversal, Shellshock) | Web | ✅ Suricata 9000002-9000005 | — |
| T1595 | Active Scanning (web scanners) | Web | ✅ Suricata 9000001 | — |
| T1059.007 | JavaScript (reflected XSS) | Web | ✅ Suricata 9000004 | — |

## Cómo se usa

### 1. Copiar las reglas al manager

```bash
# Wazuh
cp windows/rules/bhambotech_windows.xml /var/ossec/etc/rules/
cp linux/rules/bhambotech_linux.xml     /var/ossec/etc/rules/

# Suricata (añadir al final de las reglas locales)
cat web/rules/bhambotech_web.rules >> /etc/suricata/rules/local.rules
```

### 2. Instalar las respuestas activas

Cada directorio `active-response/` tiene un README con las instrucciones exactas y la configuración
XML para `ossec.conf`.

### 3. Validar

Cada directorio `attacks/` contiene los scripts que reproducen las técnicas. Lánzalos en tu propio
laboratorio aislado y comprueba que las alertas saltan.

## Requisitos

- **Wazuh 4.x** (probado con 4.14).
- **Sysmon** (Windows) con config SwiftOnSecurity + Event 10 habilitado para LSASS
  (ver [windows/README.md](windows/README.md#requisitos-de-telemetría)).
- **Suricata** (web) con `http.user_agent` / `http.uri` / `http.header` habilitados.
- **nftables** (Linux, para la respuesta activa de bloqueo).

## Filosofía

> Cada detección existe porque la técnica se ejecutó y se verificó la alerta.
> Sin prueba de disparo, no se publica.

## Roadmap

- [ ] Windows: 100 técnicas MITRE (catálogo completo en progreso)
- [ ] Linux: escalada de privilegios, persistencia, exfiltración
- [ ] Docker: escape de contenedor, minería, manipulación de imágenes
- [ ] Servidores web: ataques a aplicación (OWASP Top 10 con reglas Wazuh)

## Licencia

MIT
