## Step 1: Recover a `NotReady` Control-Plane Node (`kubelet`)

Run `kubectl get nodes` and observe that the node is `NotReady` (or transitioning to `NotReady`), even though `kube-apiserver` still responds to `kubectl`.

### Your Objectives

1. **Inspect Node and Kubelet Service Health:**
   - Check `kubectl get nodes` and `systemctl status kubelet`.
   - Read recent `kubelet` logs using `journalctl -u kubelet -n 40 --no-pager` to find the exact startup error.
2. **Locate and Fix the Kubelet Configuration Fault:**
   - Inspect `/var/lib/kubelet/config.yaml` and identify the broken `clientCAFile` path (`/etc/kubernetes/pki/ca-missing.crt` instead of `/etc/kubernetes/pki/ca.crt`).
   - Update `/var/lib/kubelet/config.yaml` to point to `/etc/kubernetes/pki/ca.crt`.
3. **Restart Kubelet and Verify Node Readiness:**
   - Run `systemctl restart kubelet` and confirm `systemctl is-active kubelet` returns `active`.
   - Wait for `kubectl get nodes` to report `Ready`.

### Verification Criteria

- `kubelet` systemd unit is `active (running)`.
- `kubectl get nodes` shows the node status as `Ready`.

### Helpful Commands

- `kubectl get nodes`
- `systemctl status kubelet`
- `journalctl -u kubelet -n 40 --no-pager`
- `grep -n clientCAFile /var/lib/kubelet/config.yaml`
