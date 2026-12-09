## Step 3: Deploy Admin Service and Configure TLS Termination

You now need to expose a new internal administration portal at `https://admin.shop.local` using TLS termination at the Ingress controller.

### Your Objectives

1. **Deploy the Admin Backend in `shop-prod`:**
   - Create a Deployment named `admin-deploy` using image `nginx:alpine` with container port `80`.
   - Expose `admin-deploy` as a ClusterIP Service named `admin-svc` on port `80`.
2. **Generate a Self-Signed Certificate & Create a TLS Secret:**
   - Use `openssl` to generate a private key (`admin.key`) and self-signed X.509 certificate (`admin.crt`) valid for 365 days with Common Name `admin.shop.local` and Subject Alternative Name `DNS:admin.shop.local`.
   - Create a Kubernetes TLS Secret named `admin-tls-secret` in `shop-prod` from `admin.crt` and `admin.key`.
3. **Create the TLS-Enabled Ingress (`admin-ingress`):**
   - Create a new Ingress named `admin-ingress` in `shop-prod` with `ingressClassName: nginx`.
   - Configure `spec.tls` for host `admin.shop.local` referencing `secretName: admin-tls-secret`.
   - Configure a rule for host `admin.shop.local` routing `/` (`pathType: Prefix`) to `admin-svc` port `80`.

### Verification Criteria

- Secret `admin-tls-secret` exists in `shop-prod` with type `kubernetes.io/tls`.
- HTTPS requests to `admin.shop.local` on the controller's HTTPS NodePort return HTTP `200` and serve the `admin-svc` welcome page, presenting your `CN=admin.shop.local` certificate.
- Plain HTTP requests to `admin.shop.local` receive an automatic `308 Permanent Redirect` to HTTPS.

### Helpful Commands

- `kubectl -n shop-prod create deployment admin-deploy --image=nginx:alpine --port=80`
- `kubectl -n shop-prod expose deployment admin-deploy --name=admin-svc --port=80 --target-port=80`
- `openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /tmp/admin.key -out /tmp/admin.crt -subj "/CN=admin.shop.local" -addext "subjectAltName=DNS:admin.shop.local"`
- `kubectl -n shop-prod create secret tls admin-tls-secret --cert=/tmp/admin.crt --key=/tmp/admin.key`
- `curl -kv --resolve admin.shop.local:<HTTPS_NODEPORT>:127.0.0.1 https://admin.shop.local:<HTTPS_NODEPORT>/`
