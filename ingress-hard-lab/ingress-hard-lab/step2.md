## Step 2: Configure Regex Path Rewriting for Subpath Routing

Now test the `/checkout` route on `shop.local`:

`curl -i -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/checkout`

`ingress-nginx` forwards the full URI `/checkout` to `checkout-svc`, whose NGINX root only serves `/` (returning `Checkout Service v1`) and `/health` (returning `Checkout OK`). As a result, `/checkout` returns `404 Not Found`.

### Your Objectives

Update `legacy-shop-ingress` in `shop-prod` to rewrite `/checkout` subpaths before forwarding to `checkout-svc`:

1. Add the required NGINX Ingress annotations to `legacy-shop-ingress`:
   - `nginx.ingress.kubernetes.io/use-regex: "true"`
   - `nginx.ingress.kubernetes.io/rewrite-target: /$2`
2. Update the `/checkout` rule on `legacy-shop-ingress`:
   - Change `path` to `/checkout(/|$)(.*)`
   - Change `pathType` to `ImplementationSpecific`
   - Keep `/catalog` working properly alongside it.

### Verification Criteria

- `curl -s -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/checkout` returns `Checkout Service v1` (HTTP 200).
- `curl -s -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/checkout/health` returns `Checkout OK` (HTTP 200).
- `curl -s -H "Host: shop.local" http://127.0.0.1:<HTTP_NODEPORT>/catalog` still returns `Catalog Service v1` (HTTP 200).

### Helpful Commands

- `kubectl -n shop-prod annotate ingress legacy-shop-ingress ...`
- `kubectl -n shop-prod edit ingress legacy-shop-ingress`
