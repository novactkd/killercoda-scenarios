#!/bin/bash
set -euo pipefail

test -x /usr/local/bin/etcd-backup.sh
grep -q "etcd-backup.sh" /etc/cron.d/etcd-backup

LATEST_SNAP=$(ls -1t /var/backups/etcd/etcd-snapshot-*.db 2>/dev/null | head -n 1)
test -n "$LATEST_SNAP"
etcdutl snapshot status "$LATEST_SNAP" >/dev/null
