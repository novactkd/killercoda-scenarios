# etcd Snapshot Backup and Disaster Recovery POC

`etcd` is the backing key-value store for all Kubernetes cluster state, including workloads, ConfigMaps, RBAC policies, and Secrets. Without a verified snapshot backup, control-plane disk corruption or accidental deletion of critical namespaces cannot be rolled back.

In this lab, you will:

1. **Standardize and automate etcd backups** using `etcdctl`, `etcdutl`, and a scheduled cron job with retention pruning.
2. **Execute a backup POC** against live application resources and simulate accidental cluster data loss.
3. **Perform a full cluster restore** into a clean data directory and validate point-in-time recovery.

Click **Start** once the control-plane environment finishes initializing.
