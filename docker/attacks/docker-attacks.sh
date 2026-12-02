#!/bin/bash
# docker-attacks.sh — Reproduce Docker attack techniques for rule validation.
# Run ONLY in an isolated lab environment.
# Each technique prints what it does and cleans up after itself.

set -e
echo "=== Docker attack validation ==="
echo "SOLO PARA LABORATORIO AISLADO"
echo ""

# --- T1610: Privileged container ---
echo "[1/10] T1610 — Contenedor privilegiado"
docker run --rm --privileged alpine echo "privileged container test" 2>/dev/null || true

# --- T1610: Host PID namespace ---
echo "[2/10] T1610 — Contenedor con --pid=host"
docker run --rm --pid=host alpine ps aux 2>/dev/null | head -5 || true

# --- T1611: Docker socket mount ---
echo "[3/10] T1611 — Montaje del socket de Docker"
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock alpine ls -la /var/run/docker.sock 2>/dev/null || true

# --- T1611: nsenter escape ---
echo "[4/10] T1611 — nsenter al PID 1 (escape)"
# This would actually escape — just log the command, don't run destructively
echo "  (simulado) nsenter -t 1 -m -u -i -n -- /bin/bash"

# --- T1496: Crypto miner indicators ---
echo "[5/10] T1496 — Indicadores de minería"
echo "  (simulado) xmrig --coin=XMR --url=stratum+tcp://pool.example.com:3333"

# --- T1612: Dangerous capabilities ---
echo "[6/10] T1612 — Capabilities peligrosas"
docker run --rm --cap-add=SYS_ADMIN alpine id 2>/dev/null || true

# --- T1070: Force remove containers ---
echo "[7/10] T1070 — Eliminación forzada"
TEMP_CTR=$(docker run -d alpine sleep 30 2>/dev/null) || true
if [ -n "$TEMP_CTR" ]; then
    docker rm -f "$TEMP_CTR" 2>/dev/null || true
fi

# --- T1552: Sensitive volume mount ---
echo "[8/10] T1552 — Montaje de /etc/shadow"
docker run --rm -v /etc/shadow:/mnt/shadow:ro alpine cat /mnt/shadow 2>/dev/null | head -1 || true

# --- T1610: Host root filesystem mount ---
echo "[9/10] T1610 — Montaje de / completo"
docker run --rm -v /:/hostfs:ro alpine ls /hostfs/etc/hostname 2>/dev/null || true

# --- T1133: Exposed Docker API (check only) ---
echo "[10/10] T1133 — API Docker TCP (solo comprobación)"
echo "  Comprobando si dockerd escucha en TCP..."
ss -tlnp 2>/dev/null | grep -E ':(2375|2376)\b' || echo "  No expuesta (bien)"

echo ""
echo "=== Validación completada ==="
echo "Revisa las alertas en el manager Wazuh."
