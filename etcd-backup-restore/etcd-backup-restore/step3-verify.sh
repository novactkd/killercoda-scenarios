#!/bin/bash
set -euo pipefail

test -d /var/lib/etcd-restored
grep -q "/var/lib/etcd-restored" /etc/kubernetes/manifests/etcd.yaml

kubectl -n prod-payments get deployment payment-api >/dev/null 2>&1
kubectl -n prod-payments get configmap payment-config >/dev/null 2>&1
kubectl -n prod-payments get secret db-credentials >/dev/null 2>&1

if kubectl get namespace post-backup-drift >/dev/null 2>&1; then
  echo "post-backup-drift still exists; point-in-time restore incomplete."
  exit 1
fi
