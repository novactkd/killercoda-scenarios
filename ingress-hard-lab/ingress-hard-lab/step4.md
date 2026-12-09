## Step 4: Harden Ingress Timeouts, Body Limits, and Inspect `nginx.conf`

The checkout API receives large order payloads and slow upstream payment gateway callbacks, causing default `1m` body limits (`413 Request Entity Too Large`) and `60s` upstream timeouts (`504 Gateway Time-out`).

### Your Objectives

1. **Apply Hardening Annotations to `legacy-shop-ingress` in `shop-prod`:**
   - Set maximum allowed request body size to `10m` (`nginx.ingress.kubernetes.io/proxy-body-size: "10m"`).
   - Set upstream proxy read timeout to `120` seconds (`nginx.ingress.kubernetes.io/proxy-read-timeout: "120"`).
   - Set upstream proxy send timeout to `120` seconds (`nginx.ingress.kubernetes.io/proxy-send-timeout: "120"`).
   - Enable Cross-Origin Resource Sharing (`nginx.ingress.kubernetes.io/enable-cors: "true"`).
2. **Audit the Generated NGINX Configuration:**
   - Exec into the running `ingress-nginx-controller` pod in the `ingress-nginx` namespace and inspect `/etc/nginx/nginx.conf` to confirm that `client_max_body_size 10m;` and `proxy_read_timeout 120s;` were rendered into the `shop.local` server block.

### Verification Criteria

- All four annotations are present on `legacy-shop-ingress` in `shop-prod`.
- `/etc/nginx/nginx.conf` inside the active `ingress-nginx-controller` pod reflects `client_max_body_size 10m` and `proxy_read_timeout 120s`.

### Helpful Commands

- `kubectl -n shop-prod annotate ingress legacy-shop-ingress --overwrite ...`
- `kubectl -n ingress-nginx exec deploy/ingress-nginx-controller -- grep -E "client_max_body_size|proxy_read_timeout" /etc/nginx/nginx.conf`
