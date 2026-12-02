#!/bin/bash
# docker-kill.sh — Wazuh active response: kills a malicious container.
# Receives alert JSON on stdin (Wazuh AR protocol).
# Extracts the container ID from the alert's full_log field.
# Environment:
#   WHITELIST — space-separated container names to never kill (default: none)

LOCAL=$(dirname "$0")
WHITELIST="${WHITELIST:-}"

read -r INPUT_JSON

CONTAINER_ID=$(echo "$INPUT_JSON" | python3 -c "
import sys, json, re
try:
    data = json.load(sys.stdin)
    log = data.get('parameters',{}).get('alert',{}).get('full_log','')
    # Match docker run/exec <hash> or container name
    m = re.search(r'docker\s+(?:run|exec)\s+(?:-[^\s]+\s+)*([a-f0-9]{12,64}|[a-zA-Z0-9_.-]+)', log)
    if m: print(m.group(1))
except: pass
" 2>/dev/null)

if [ -z "$CONTAINER_ID" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') docker-kill: no container ID found in alert" >> /var/ossec/logs/active-responses.log
    exit 0
fi

# Check whitelist
for name in $WHITELIST; do
    if [ "$CONTAINER_ID" = "$name" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') docker-kill: $CONTAINER_ID is whitelisted, skipping" >> /var/ossec/logs/active-responses.log
        exit 0
    fi
done

# Kill and remove
docker kill "$CONTAINER_ID" 2>/dev/null
docker rm -f "$CONTAINER_ID" 2>/dev/null

echo "$(date '+%Y-%m-%d %H:%M:%S') docker-kill: container $CONTAINER_ID killed and removed" >> /var/ossec/logs/active-responses.log
exit 0
