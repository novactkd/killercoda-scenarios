## Step 2: Create POC Workload, Take Snapshot, and Simulate Data Loss

To validate end-to-end disaster recovery, deploy a stateful set of Kubernetes objects, capture a point-in-time snapshot, and then simulate accidental deletion plus post-backup cluster drift.

### 1. Deploy Critical POC Resources

Create a `prod-payments` namespace containing a Deployment, a ConfigMap, and a Secret:

```bash
kubectl create namespace prod-payments

kubectl -n prod-payments create configmap payment-config \
  --from-literal=CURRENCY=USD \
  --from-literal=GATEWAY_MODE=live

kubectl -n prod-payments create secret generic db-credentials \
  --from-literal=DB_USER=payments_admin \
  --from-literal=DB_PASS=S3cureP@ssw0rd!

kubectl -n prod-payments create deployment payment-api \
  --image=registry.k8s.io/pause:3.9 \
  --replicas=2

kubectl -n prod-payments get all,cm,secret
```{{exec}}

### 2. Capture and Verify the Pre-Disaster POC Snapshot

Take an explicit snapshot named `/var/backups/etcd/poc-pre-disaster.db` and inspect its hash, revision, and total keys:

```bash
ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /var/backups/etcd/poc-pre-disaster.db

chmod 600 /var/backups/etcd/poc-pre-disaster.db
etcdutl snapshot status /var/backups/etcd/poc-pre-disaster.db --write-out=table
```{{exec}}

### 3. Simulate Catastrophic Data Loss and Post-Backup Drift

Delete the `prod-payments` namespace and create a new namespace (`post-backup-drift`) that did not exist when the snapshot was taken:

```bash
kubectl delete namespace prod-payments
kubectl create namespace post-backup-drift
kubectl get namespaces
```{{exec}}

The `prod-payments` namespace and its credentials are now completely gone from the live cluster.
