#!/bin/bash
set -euo pipefail

systemctl is-active kubelet | grep -qx "active"

NOT_READY=$(kubectl get nodes --no-headers | awk '$2 != "Ready" {print $1}')
if [ -n "$NOT_READY" ]; then
  echo "Node(s) still not Ready: $NOT_READY"
  exit 1
fi
