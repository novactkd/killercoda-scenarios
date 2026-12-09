## Step 3: Enforce Zero-Trust Microsegmentation with Ingress & Egress NetworkPolicies

Currently, `rogue-pod` (`app=rogue`) in `fin-core` can reach both `api-gateway-svc` and `ledger-svc`, and `frontend` can bypass `api-gateway` to query `ledger-svc` directly.

### Your Objectives

Create four `networking.k8s.io/v1` `NetworkPolicy` resources in namespace **`fin-core`** to enforce strict least-privilege traffic flow:

1. **`default-deny-all`:**
   - Select all pods in `fin-core` (`podSelector: {}`) and block both `Ingress` and `Egress` by default.
2. **`allow-frontend-egress`:**
   - Select pods with `app: frontend`.
   - Allow `Egress` **only** to pods with `app: api-gateway` on TCP port `8080`, **and** DNS queries (UDP and TCP port `53`) to `kube-system` pods (`namespaceSelector` matching `kubernetes.io/metadata.name: kube-system` and `podSelector` matching `k8s-app: kube-dns`).
3. **`allow-api-gateway`:**
   - Select pods with `app: api-gateway`.
   - Allow `Ingress` **only** from pods with `app: frontend` on TCP port `8080`.
   - Allow `Egress` **only** to pods with `app: ledger` on TCP port `9090`, **and** DNS queries (UDP and TCP port `53`) to `kube-system` (`k8s-app: kube-dns`).
4. **`allow-ledger-ingress`:**
   - Select pods with `app: ledger`.
   - Allow `Ingress` **only** from pods with `app: api-gateway` on TCP port `9090`.

> **Exam Tip:** Whenever `Egress` is restricted by a `default-deny` policy, pods cannot resolve Service names unless UDP/TCP port `53` egress to CoreDNS is explicitly permitted.

### Verification Criteria

- `frontend` → `http://api-gateway-svc` succeeds (`API-GATEWAY-200`).
- `api-gateway` → `http://ledger-svc:9090` succeeds (`LEDGER-DB-200`).
- `frontend` → `http://ledger-svc:9090` times out (blocked).
- `rogue-pod` → `http://api-gateway-svc` and `http://ledger-svc:9090` time out (blocked).

### Helpful Commands

- `kubectl -n kube-system get ns kube-system --show-labels`
- `kubectl -n fin-core get networkpolicy`
- `kubectl -n fin-core exec rogue-pod -- wget -qO- -T 2 http://api-gateway-svc`
