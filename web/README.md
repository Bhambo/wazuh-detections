# Web — detecciones Wazuh + Suricata

18 reglas en total: 13 reglas Wazuh (access logs) + 5 reglas Suricata (tráfico de red).

## Reglas Wazuh (`rules/bhambotech_web_wazuh.xml`)

| ID | Nivel | Técnica MITRE | Qué detecta |
|---|---|---|---|
| 110400 | 12 | T1190 | Inyección SQL en URL |
| 110401 | 12 | T1190 | Path traversal en URL |
| 110402 | 10 | T1059.007 | Cross-Site Scripting (XSS) en URL |
| 110403 | 14 | T1190 | Inyección de comandos en URL |
| 110404 | 12 | T1190 | LFI/RFI (php://, data://, phar://) |
| 110405 | 8 | T1595 | Escáner de vulnerabilidades por User-Agent |
| 110406 | 14 | T1505.003 | Acceso a web shell conocida |
| 110407 | 14 | T1190 | Log4Shell (JNDI injection) |
| 110408 | 14 | T1190 | Shellshock (CVE-2014-6271) |
| 110409 | 12 | T1190 | HTTP request smuggling |
| 110410 | 12 | T1190 | Server-Side Template Injection (SSTI) |
| 110411 | 10 | T1110 | WordPress xmlrpc.php brute force |
| 110412 | 10 | T1595 | Ráfaga de 404 (fuerza bruta de directorios) |

## Reglas Suricata (`rules/bhambotech_web.rules`)

| SID | Técnica MITRE | Qué detecta |
|---|---|---|
| 9000001 | T1595 | Escáner web por User-Agent (sqlmap, nikto, nuclei…) |
| 9000002 | T1190 | Inyección SQL en la URL |
| 9000003 | T1190 | Path traversal en la URL |
| 9000004 | T1059.007 | XSS reflejado en la URL |
| 9000005 | T1190 | Shellshock en cabecera HTTP |

Rango Suricata local `9000000+`. Complementan ET Open para tráfico HTTP plano.

## Telemetría necesaria

**Wazuh**: access logs de Apache (`/var/log/apache2/access.log`) o Nginx (`/var/log/nginx/access.log`)
configurados en el agente con `log_format: apache` o `log_format: nginx-errorlog`.

**Suricata**: `http.user_agent`, `http.uri` y `http.header` habilitados en la config.
