# Web — reglas Suricata

## Reglas (`rules/`)

| SID | Técnica MITRE | Qué detecta |
|---|---|---|
| 9000001 | T1595 | Escáner web por User-Agent (sqlmap, nikto, nuclei…) |
| 9000002 | T1190 | Inyección SQL en la URL |
| 9000003 | T1190 | Path traversal en la URL |
| 9000004 | T1059.007 | XSS reflejado en la URL |
| 9000005 | T1190 | Shellshock en cabecera HTTP |

Rango local `9000000+`. Complementan ET Open para tráfico HTTP plano.
Validadas contra DVWA y Juice Shop con sqlmap, nikto y gobuster.
