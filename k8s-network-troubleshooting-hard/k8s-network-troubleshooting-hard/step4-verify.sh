#!/bin/bash
set -euo pipefail

# Compliance scanner in audit-ops must succeed
R_AUDIT=$(kubectl -n audit-ops exec auditor -- wget -qO- -T 3 http://ledger-svc.fin-core.svc.cluster.local:9090 2>/dev/null || true)
if [ "$R_AUDIT" != "LEDGER-DB-200" ]; then
  echo "Expected 'LEDGER-DB-200' from audit-ops/auditor -> ledger-svc:9090, got: '$R_AUDIT'"
  exit 1
fi

# intern-pod in the same audit-ops namespace must be blocked (verifies AND logic)
if kubectl -n audit-ops exec intern-pod -- wget -qO- -T 2 http://ledger-svc.fin-core.svc.cluster.local:9090 >/dev/null 2>&1; then
  echo "Security violation: intern-pod in audit-ops must NOT reach ledger-svc (check AND vs OR selector indentation)"
  exit 1
fi

# rogue-pod in fin-core must still be blocked
if kubectl -n fin-core exec rogue-pod -- wget -qO- -T 2 http://ledger-svc.fin-core.svc.cluster.local:9090 >/dev/null 2>&1; then
  echo "Security violation: rogue-pod in fin-core must NOT reach ledger-svc"
  exit 1
fi
