## Step 1: Configure Automated etcd Snapshot Backups

On a `kubeadm` cluster, `etcd` runs as a static pod defined in `/etc/kubernetes/manifests/etcd.yaml` and enforces mutual TLS authentication.

### 1. Inspect the etcd Static Pod Configuration

Check the client endpoint and PKI certificate flags configured on the running `etcd` pod:

```bash
grep -E "listen-client-urls|cert-file|key-file|trusted-ca-file" /etc/kubernetes/manifests/etcd.yaml
```{{exec}}

You should see:
- Endpoint: `https://127.0.0.1:2379`
- CA certificate: `/etc/kubernetes/pki/etcd/ca.crt`
- Server certificate: `/etc/kubernetes/pki/etcd/server.crt`
- Server key: `/etc/kubernetes/pki/etcd/server.key`

### 2. Create a Reusable Cluster Backup Script

Create `/usr/local/bin/etcd-backup.sh` to take a consistent snapshot, verify its integrity with `etcdutl`, lock down permissions (snapshots contain unencrypted Secrets), and prune backups older than 7 days:

```bash
cat <<'EOF' > /usr/local/bin/etcd-backup.sh
#!/bin/bash
set -euo pipefail

BACKUP_DIR="/var/backups/etcd"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
SNAPSHOT_FILE="${BACKUP_DIR}/etcd-snapshot-${TIMESTAMP}.db"

mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"

ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save "${SNAPSHOT_FILE}"

chmod 600 "${SNAPSHOT_FILE}"

# Verify snapshot integrity and revision metadata
etcdutl snapshot status "${SNAPSHOT_FILE}" --write-out=table

# Retain snapshots for 7 days
find "${BACKUP_DIR}" -type f -name "etcd-snapshot-*.db" -mtime +7 -delete
EOF

chmod 700 /usr/local/bin/etcd-backup.sh
```{{exec}}

### 3. Schedule Recurring Backups and Run an Initial Test

Configure a system cron job to trigger automated backups every 6 hours across the cluster, then execute the script immediately to confirm it succeeds:

```bash
cat <<'EOF' > /etc/cron.d/etcd-backup
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 */6 * * * root /usr/local/bin/etcd-backup.sh >> /var/log/etcd-backup.log 2>&1
EOF

chmod 644 /etc/cron.d/etcd-backup
/usr/local/bin/etcd-backup.sh
```{{exec}}

Confirm the snapshot file is stored with `600` permissions:

```bash
ls -lh /var/backups/etcd/
```{{exec}}
