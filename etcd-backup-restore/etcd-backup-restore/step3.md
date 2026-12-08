## Step 3: Restore Cluster State from etcd Snapshot

Restoring an etcd snapshot creates a new logical cluster data directory. Always stop control-plane static pods (`kube-apiserver` and `etcd`) before restoring so no active clients write to the database during recovery.

### 1. Quiesce the Control Plane Static Pods

Temporarily move `kube-apiserver.yaml` and `etcd.yaml` out of `/etc/kubernetes/manifests/` so `kubelet` stops both containers cleanly:

```bash
mkdir -p /tmp/k8s-manifests-backup
mv /etc/kubernetes/manifests/kube-apiserver.yaml /tmp/k8s-manifests-backup/
mv /etc/kubernetes/manifests/etcd.yaml /tmp/k8s-manifests-backup/

# Wait until etcd and kube-apiserver containers stop
while crictl ps 2>/dev/null | grep -qE "etcd|kube-apiserver"; do
  sleep 2
done
echo "Control-plane static pods stopped."
```{{exec}}

### 2. Restore the Snapshot into a Clean Data Directory

Use `etcdutl snapshot restore` to initialize `/var/lib/etcd-restored` from `/var/backups/etcd/poc-pre-disaster.db`:

```bash
etcdutl snapshot restore /var/backups/etcd/poc-pre-disaster.db \
  --data-dir /var/lib/etcd-restored
```{{exec}}

### 3. Point the etcd Static Pod Manifest to the Restored Directory

Update the `etcd-data` volume `hostPath` in the saved `etcd.yaml` manifest from `/var/lib/etcd` to `/var/lib/etcd-restored`, then move the manifests back into `/etc/kubernetes/manifests/`:

```bash
sed -i 's|path: /var/lib/etcd$|path: /var/lib/etcd-restored|g' /tmp/k8s-manifests-backup/etcd.yaml

mv /tmp/k8s-manifests-backup/etcd.yaml /etc/kubernetes/manifests/
mv /tmp/k8s-manifests-backup/kube-apiserver.yaml /etc/kubernetes/manifests/
```{{exec}}

### 4. Wait for API Server Recovery and Validate Point-in-Time State

Wait for `kubectl` to reconnect to the restored control plane:

```bash
until kubectl get nodes >/dev/null 2>&1; do
  echo "Waiting for kube-apiserver to start..."
  sleep 3
done
kubectl get nodes
```{{exec}}

Verify that `prod-payments` (along with its Deployment, ConfigMap, and Secret) is fully recovered, and `post-backup-drift` has been rolled back:

```bash
kubectl -n prod-payments get deployment,configmap,secret
kubectl -n prod-payments get secret db-credentials -o jsonpath='{.data.DB_USER}' | base64 -d && echo ""
kubectl get namespaces
```{{exec}}
