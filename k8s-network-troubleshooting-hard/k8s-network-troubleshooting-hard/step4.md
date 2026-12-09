## Step 4: Configure Cross-Namespace NetworkPolicy Rules (`AND` vs `OR` Selectors)

The security compliance team runs an automated audit pod named `auditor` (labeled `role=compliance-scanner`) inside the `audit-ops` namespace (labeled `env=security`). Another pod named `intern-pod` (labeled `role=intern`) also runs in `audit-ops`.

### Your Objectives

Update `allow-ledger-ingress` (or add a dedicated `NetworkPolicy`) in the **`fin-core`** namespace so that:

1. Pods in namespaces labeled `env: security` **AND** carrying pod label `role: compliance-scanner` can reach `app: ledger` pods on TCP port `9090`.
2. Other pods in `audit-ops` (such as `intern-pod` with `role: intern`) remain **blocked** from reaching `ledger-svc`.

> **Exam Trap (`AND` vs `OR`):** In a NetworkPolicy `from` block, placing `namespaceSelector` and `podSelector` under the **same** list item (`- namespaceSelector: ...` followed directly by `podSelector: ...` without a leading `-`) evaluates as **AND**. Placing a `-` before `podSelector` creates two separate rules evaluated as **OR**, which would grant access to every `role=compliance-scanner` pod in any namespace and every pod in `env=security`!

### Verification Criteria

- `kubectl -n audit-ops exec auditor -- wget -qO- -T 3 http://ledger-svc.fin-core.svc.cluster.local:9090` returns `LEDGER-DB-200`.
- `kubectl -n audit-ops exec intern-pod -- wget -qO- -T 2 http://ledger-svc.fin-core.svc.cluster.local:9090` times out (blocked).
- `rogue-pod` in `fin-core` remains blocked from `ledger-svc`.

### Helpful Commands

- `kubectl -n audit-ops get pods --show-labels`
- `kubectl get ns audit-ops --show-labels`
- `kubectl -n fin-core edit networkpolicy allow-ledger-ingress`
