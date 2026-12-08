#!/bin/bash
set -euo pipefail

test -f /var/backups/etcd/poc-pre-disaster.db
etcdutl snapshot status /var/backups/etcd/poc-pre-disaster.db >/dev/null

if kubectl get namespace prod-payments >/dev/null 2>&1; then
  echo "prod-payments namespace still exists; delete it to simulate data loss."
  exit 1
fi

kubectl get namespace post-backup-drift >/dev/null 2>&1
