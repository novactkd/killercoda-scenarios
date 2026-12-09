## Step 1: Diagnose and Repair Cluster DNS (CoreDNS)

Pods in `fin-core` cannot resolve any Kubernetes Service names or external domains, even though `kubectl -n kube-system get pods` shows `coredns` pods as `Running`.

### Your Objectives

1. **Reproduce the DNS Failure:**
   Run `nslookup api-gateway-svc.fin-core.svc.cluster.local` from the `frontend` deployment in `fin-core` and observe the failure (`NXDOMAIN` / `SERVFAIL`).
2. **Inspect the CoreDNS Configuration:**
   Examine the `coredns` ConfigMap in the `kube-system` namespace (`kubectl -n kube-system get cm coredns -o yaml`). Identify two misconfigurations in the `Corefile`:
   - The `kubernetes` plugin is configured for the wrong cluster domain instead of `cluster.local`.
   - The `forward` plugin points to a dead local listener (`127.0.0.1:5353`) instead of `/etc/resolv.conf`.
3. **Repair CoreDNS and Force Reload:**
   - Edit `cm/coredns` in `kube-system` so the `kubernetes` plugin serves `cluster.local` and `forward` uses `. /etc/resolv.conf`.
   - Trigger a rollout restart of `deployment/coredns` in `kube-system` so all CoreDNS pods pick up the corrected configuration immediately.

### Verification Criteria

- `kubectl -n fin-core exec deploy/frontend -- nslookup kubernetes.default.svc.cluster.local` resolves cleanly.
- `kubectl -n fin-core exec deploy/frontend -- nslookup api-gateway-svc.fin-core.svc.cluster.local` resolves to the Service ClusterIP.

### Helpful Commands

- `kubectl -n kube-system get pods -l k8s-app=kube-dns`
- `kubectl -n kube-system edit cm coredns`
- `kubectl -n kube-system rollout restart deployment coredns`
