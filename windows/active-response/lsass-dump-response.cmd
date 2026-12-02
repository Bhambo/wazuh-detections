@echo off
rem Envoltorio que Wazuh ejecuta en el agente Windows. Reenvia el JSON de la alerta (stdin)
rem al script de PowerShell, que es quien mata el volcado y borra el .dmp robado.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0lsass-dump-response.ps1"
