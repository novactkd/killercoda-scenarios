## Step 2: Fix Broken ClusterIP Services, TargetPorts, and NodePort Exposure

Now that DNS resolves properly, test HTTP connectivity across the `fin-core` tier chain:
- `frontend` → `http://api-gateway-svc.fin-core.svc.cluster.local`
- `api-gateway` → `http://ledger-svc.fin-core.svc.cluster.local:9090`
- External host → `http://127.0.0.1:30880`

All three requests fail due to Service misconfigurations.

### Your Objectives

1. **Repair `api-gateway-svc` (`fin-core`):**
   - Inspect `Endpoints` and pod labels. Fix the Service selector so it matches the `api-gateway` pods, and set `targetPort` to the container's actual listening port (`8080`) while keeping Service `port: 80`.
2. **Repair `ledger-svc` (`fin-core`):**
   - Notice `ledger-svc` already has a populated `Endpoints` IP, yet connections are refused! Inspect the `ledger` pod's listening port (`9090`) and update `ledger-svc` so `targetPort` matches `9090` (keeping Service `port: 9090`).
3. **Fix External Exposure on `gateway-public-svc` (`fin-core`):**
   - Convert `gateway-public-svc` from `ClusterIP` to `NodePort`, set `nodePort: 30880`, and ensure `targetPort` forwards traffic to port `8080` on the `api-gateway` pods.

### Verification Criteria

- `kubectl -n fin-core exec deploy/frontend -- wget -qO- -T 3 http://api-gateway-svc` outputs `API-GATEWAY-200`.
- `kubectl -n fin-core exec deploy/api-gateway -- wget -qO- -T 3 http://ledger-svc:9090` outputs `LEDGER-DB-200`.
- `curl -sS --max-time 3 http://127.0.0.1:30880` from the controlplane host outputs `API-GATEWAY-200`.

### Helpful Commands

- `kubectl -n fin-core get svc,ep,pods --show-labels`
- `kubectl -n fin-core describe deploy api-gateway ledger`
- `kubectl -n fin-core edit svc api-gateway-svc`
