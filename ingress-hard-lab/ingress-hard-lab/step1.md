## Step 1: Diagnose and Fix Broken IngressClass and Service Endpoints

An existing Ingress named `legacy-shop-ingress` in namespace `shop-prod` is supposed to route `http://shop.local/catalog` to `catalog-svc`, but requests fail.

### Your Objectives

1. **Discover the Ingress Controller NodePorts:**
   Inspect the `ingress-nginx-controller` Service in the `ingress-nginx` namespace to find the external NodePort mapped to port `80` (HTTP) and port `443` (HTTPS).
2. **Fix the Unclaimed Ingress Resource:**
   Check available `IngressClass` resources in the cluster. `legacy-shop-ingress` is currently ignored by `ingress-nginx` because it lacks an `ingressClassName` (and no default `IngressClass` is marked). Update `legacy-shop-ingress` to use the `nginx` IngressClass.
3. **Troubleshoot and Repair `catalog-svc`:**
   Test `http://shop.local/catalog` using `curl -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/catalog`. You will receive a `503 Service Temporarily Unavailable` error.
   - Inspect `Endpoints` for `catalog-svc` and compare the Service's label selector and `targetPort` against the pods managed by `catalog-deploy`.
   - Fix both the selector and `targetPort` on `catalog-svc` so traffic reaches container port `80` on the `catalog-deploy` pods.

### Verification Criteria

- `legacy-shop-ingress` uses `ingressClassName: nginx`.
- `catalog-svc` has two ready endpoints matching `catalog-deploy` pods on port `80`.
- `curl -s -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/catalog` returns:
  `Catalog Service v1`

### Helpful Commands

- `kubectl get svc -n ingress-nginx`
- `kubectl get ingressclass`
- `kubectl -n shop-prod get ep,svc,pods --show-labels`
- `kubectl -n shop-prod edit svc catalog-svc` (or `kubectl patch`)
