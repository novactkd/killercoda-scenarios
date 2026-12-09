## Lab Complete: Control Plane, Static Pods, RBAC & Workload Probes Verified

You diagnosed and repaired four core CKA/CKAD failure domains from end to end:

- **Node & Kubelet Recovery:** Traced a `NotReady` node via `systemctl` and `journalctl`, corrected `clientCAFile` in `/var/lib/kubelet/config.yaml`, and restored node readiness.
- **Static Pod Troubleshooting:** Used `crictl` to inspect a crash-looping control-plane container and fixed `--kubeconfig` inside `/etc/kubernetes/manifests/kube-scheduler.yaml`.
- **RBAC Authorization:** Fixed both `apiGroups`/`verbs` on a `Role` and `kind: ServiceAccount` subject binding on a `RoleBinding`, verified via `kubectl auth can-i`.
- **Workload Config & Readiness:** Resolved a `CreateContainerConfigError` Secret key mismatch and aligned an HTTP `readinessProbe` with container port `80` so `Endpoints` populated automatically.
