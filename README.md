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
| **Windows** | 38 reglas Wazuh (Sysmon) en 7 archivos por táctica | Destruye volcados de LSASS en tiempo real | [windows/](windows/) |
| **Linux** | 12 reglas Wazuh (SSH, escalada, persistencia, evasión) | Bloqueo de IP con nftables | [linux/](linux/) |
| **Docker** | 15 reglas Wazuh (escape, minería, privilegios, API) | Mata contenedor malicioso | [docker/](docker/) |
| **Web** | 13 reglas Wazuh + 5 Suricata (OWASP Top 10) | — | [web/](web/) |

## Cobertura MITRE ATT&CK

| ID | Técnica | Plataforma | Detección | Respuesta |
|---|---|---|---|---|
| T1003.001 | OS Credential Dumping: LSASS Memory | Windows | ✅ 110030 + 110031 | ✅ mata proceso + destruye dump |
| T1003.002 | OS Credential Dumping: SAM | Windows | ✅ 110032 | — |
| T1059.001 | PowerShell (encoded/download cradle) | Windows | ✅ 110020 + 110040 | — |
| T1059.003 | cmd.exe recon chain | Windows | ✅ 110041 | — |
| T1059.005 | VBScript/WScript | Windows | 🔶 110042 | — |
| T1047 | WMI process create | Windows | 🔶 110043 | — |
| T1053.005 | Scheduled Task | Windows | ✅ 110021 | — |
| T1218.005 | mshta proxy execution | Windows | ✅ 110044 | — |
| T1218.010 | regsvr32 Squiblydoo | Windows | ✅ 110045 | — |
| T1218.011 | rundll32 proxy execution | Windows | 🔶 110046 | — |
| T1127.001 | MSBuild inline task | Windows | ✅ 110047 | — |
| T1218.007 | msiexec remote install | Windows | ✅ 110048 | — |
| T1562.001 | Disable/exclude Defender | Windows | ✅ 110060 + 110061 | — |
| T1070.001 | Clear event logs | Windows | ✅ 110062 | — |
| T1562.004 | Disable firewall | Windows | 🔶 110063 | — |
| T1140 | certutil decode | Windows | ✅ 110064 | — |
| T1105 | certutil/bitsadmin download | Windows | 🔶 110065 + 110144 | — |
| T1547.001 | Registry Run key persistence | Windows | 🔶 110080 | — |
| T1543.003 | New service (`sc create`) | Windows | 🔶 110081 | — |
| T1546.008 | Accessibility backdoor | Windows | 🔶 110082 | — |
| T1546.012 | IFEO Debugger hijack | Windows | 🔶 110083 | — |
| T1547.004 | Winlogon Shell/Userinit | Windows | 🔶 110084 | — |
| T1197 | BITS job persistence | Windows | 🔶 110085 | — |
| T1548.002 | UAC bypass (fodhelper/eventvwr) | Windows | 🔶 110100 + 110101 | — |
| T1055 | Process injection (CreateRemoteThread) | Windows | 🔶 110102 | — |
| T1082+ | Discovery burst (≥4 recon tools/60s) | Windows | 🔶 110120 + 110121 | — |
| T1518.001 | Security software discovery | Windows | 🔶 110122 | — |
| T1490 | Shadow copy deletion (ransomware) | Windows | 🔶 110140 | — |
| T1489 | Service stop | Windows | 🔶 110141 | — |
| T1529 | Forced shutdown/reboot | Windows | 🔶 110142 | — |
| T1560.001 | Archive for exfiltration | Windows | 🔶 110143 | — |
| T1036.003 | Binary masquerading | Windows | 🔶 110067 | — |
| T1070.006 | Timestomping | Windows | 🔶 110068 | — |
| T1218.004 | InstallUtil proxy | Windows | 🔶 110066 | — |
| T1110 | Brute Force (SSH) | Linux | ✅ 110010 + 110011 | ✅ bloqueo IP nftables |
| T1136.001 | Local account creation | Linux | ✅ 110202 | — |
| T1098 | Account added to privileged group | Linux | ✅ 110203 | — |
| T1222.002 | chmod 777 / SUID/SGID | Linux | ✅ 110205 | — |
| T1070.002 | Log truncation/deletion | Linux | ✅ 110206 | — |
| T1046 | Network scanning (nmap) | Linux | ✅ 110209 | — |
| T1548.003 | sudoers modification | Linux | 🔶 110200 | — |
| T1053.003 | Cron persistence | Linux | 🔶 110201 | — |
| T1547.006 | Kernel module (rootkit) | Linux | 🔶 110204 | — |
| T1059.004 | Reverse shell | Linux | 🔶 110207 | — |
| T1105 | curl/wget to /tmp or pipe to sh | Linux | 🔶 110208 | — |
| T1610 | Deploy Container (privileged/host namespace/root mount) | Docker | 🔶 110300 + 110301 + 110314 | ✅ mata contenedor |
| T1611 | Escape to Host (socket mount/nsenter/chroot) | Docker | 🔶 110302 + 110303 | ✅ mata contenedor |
| T1496 | Resource Hijacking (crypto mining) | Docker | 🔶 110304 | ✅ mata contenedor |
| T1525 | Implant Internal Image (untrusted registry) | Docker | 🔶 110305 | — |
| T1612 | Build Image on Host (dangerous capabilities) | Docker | 🔶 110306 | — |
| T1053.007 | Container Orchestration Job (cron) | Docker | 🔶 110307 | — |
| T1070 | Indicator Removal (force remove containers) | Docker | 🔶 110308 | — |
| T1552 | Unsecured Credentials (sensitive volume mount) | Docker | 🔶 110309 | — |
| T1133 | External Remote Services (Docker API TCP) | Docker | 🔶 110312 | ✅ mata contenedor |
| T1190 | SQLi / traversal / command injection / LFI / SSTI / Log4Shell | Web | 🔶 110400-110404 + 110407-110410 + ✅ Suricata | — |
| T1505.003 | Web Shell access | Web | 🔶 110406 | — |
| T1110 | WordPress xmlrpc brute force | Web | 🔶 110411 | — |
| T1595 | Active Scanning (scanners + 404 burst) | Web | 🔶 110405 + 110412 + ✅ Suricata 9000001 | — |
| T1059.007 | XSS (reflected) | Web | 🔶 110402 + ✅ Suricata 9000004 | — |

## Cómo se usa

### 1. Copiar las reglas al manager

```bash
# Wazuh
cp windows/rules/bhambotech_*.xml /var/ossec/etc/rules/
cp linux/rules/bhambotech_*.xml   /var/ossec/etc/rules/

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
- [x] Docker: escape de contenedor, minería, privilegios, API expuesta (15 reglas)
- [x] Servidores web: OWASP Top 10 con reglas Wazuh + Suricata (18 reglas)

## Licencia

MIT
