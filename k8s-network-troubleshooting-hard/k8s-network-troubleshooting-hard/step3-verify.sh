#!/bin/bash
set -euo pipefail

kubectl -n fin-core get networkpolicy default-deny-all >/dev/null

# Allowed flows must work
R1=$(kubectl -n fin-core exec deploy/frontend -- wget -qO- -T 3 http://api-gateway-svc.fin-core.svc.cluster.local 2>/dev/null || true)
[ "$R1" = "API-GATEWAY-200" ]

R2=$(kubectl -n fin-core exec deploy/api-gateway -- wget -qO- -T 3 http://ledger-svc.fin-core.svc.cluster.local:9090 2>/dev/null || true)
[ "$R2" = "LEDGER-DB-200" ]

# Unauthorized flows must be blocked
if kubectl -n fin-core exec deploy/frontend -- wget -qO- -T 2 http://ledger-svc.fin-core.svc.cluster.local:9090 >/dev/null 2>&1; then
  echo "Security violation: frontend should NOT be able to reach ledger-svc directly"
  exit 1
fi

if kubectl -n fin-core exec rogue-pod -- wget -qO- -T 2 http://api-gateway-svc.fin-core.svc.cluster.local >/dev/null 2>&1; then
  echo "Security violation: rogue-pod should NOT be able to reach api-gateway-svc"
  exit 1
fi

if kubectl -n fin-core exec rogue-pod -- wget -qO- -T 2 http://ledger-svc.fin-core.svc.cluster.local:9090 >/dev/null 2>&1; then
  echo "Security violation: rogue-pod should NOT be able to reach ledger-svc"
  exit 1
fi
