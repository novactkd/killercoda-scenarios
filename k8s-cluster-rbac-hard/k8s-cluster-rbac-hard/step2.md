## Step 2: Diagnose and Repair a Broken Static Pod (`kube-scheduler`)

Now that `kubelet` is healthy, inspect the workloads in namespace `payments-prod`. The two `batch-worker` pods are stuck in `Pending` with no node assigned.

### Your Objectives

1. **Confirm Why `batch-worker` Pods Are `Pending`:**
   - Run `kubectl -n payments-prod get pods -o wide` and `kubectl -n payments-prod describe pod -l app=batch-worker` to verify that no scheduler events are occurring.
2. **Diagnose `kube-scheduler` via Static Pod Manifest & `crictl`:**
   - Check `kubectl -n kube-system get pods` and inspect the failing `kube-scheduler` container logs using `crictl ps -a` and `crictl logs <CONTAINER_ID>`.
   - Inspect `/etc/kubernetes/manifests/kube-scheduler.yaml` and locate the invalid `--kubeconfig` flag pointing to `/etc/kubernetes/scheduler-broken.conf` instead of `/etc/kubernetes/scheduler.conf`.
3. **Repair the Static Pod Manifest:**
   - Edit `/etc/kubernetes/manifests/kube-scheduler.yaml` so `--kubeconfig=/etc/kubernetes/scheduler.conf` is used.
   - Because `kubelet` watches `/etc/kubernetes/manifests/`, it will automatically recreate the `kube-scheduler` static pod.

### Verification Criteria

- `kube-scheduler-controlplane` in `kube-system` is `1/1 Running`.
- Both `batch-worker` pods in `payments-prod` are scheduled and `1/1 Running`.

### Helpful Commands

- `kubectl -n payments-prod get pods -o wide`
- `kubectl -n kube-system get pods`
- `crictl ps -a | grep scheduler`
- `vi /etc/kubernetes/manifests/kube-scheduler.yaml`
