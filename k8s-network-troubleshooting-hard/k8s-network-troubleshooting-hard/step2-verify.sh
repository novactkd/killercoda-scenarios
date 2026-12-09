#!/bin/bash
set -euo pipefail

R1=$(kubectl -n fin-core exec deploy/frontend -- wget -qO- -T 3 http://api-gateway-svc.fin-core.svc.cluster.local 2>/dev/null || true)
if [ "$R1" != "API-GATEWAY-200" ]; then
  echo "Expected 'API-GATEWAY-200' from frontend -> api-gateway-svc, got: '$R1'"
  exit 1
fi

R2=$(kubectl -n fin-core exec deploy/api-gateway -- wget -qO- -T 3 http://ledger-svc.fin-core.svc.cluster.local:9090 2>/dev/null || true)
if [ "$R2" != "LEDGER-DB-200" ]; then
  echo "Expected 'LEDGER-DB-200' from api-gateway -> ledger-svc:9090, got: '$R2'"
  exit 1
fi

R3=$(curl -sS --max-time 3 http://127.0.0.1:30880 2>/dev/null || true)
if [ "$R3" != "API-GATEWAY-200" ]; then
  echo "Expected 'API-GATEWAY-200' from NodePort 30880, got: '$R3'"
  exit 1
fi
