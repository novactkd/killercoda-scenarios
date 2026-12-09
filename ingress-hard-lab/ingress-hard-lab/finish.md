## Lab Complete: Kubernetes Ingress Mastery Verified

You manually diagnosed, built, and hardened a multi-service NGINX Ingress setup from the command line:

- **IngressClass & Service Debugging:** Bound `legacy-shop-ingress` to `ingressClassName: nginx` and repaired mismatched pod label selectors and `targetPort` mappings on `catalog-svc`.
- **Regex Subpath Rewriting:** Configured `use-regex: "true"` and `rewrite-target: /$2` with `ImplementationSpecific` paths so `/checkout` subpaths map cleanly to root backend endpoints.
- **TLS Termination:** Generated an SAN-enabled X.509 certificate, stored it in a `kubernetes.io/tls` Secret, and verified SNI handshake and HTTPS routing for `admin.shop.local`.
- **Controller Tuning & Config Auditing:** Applied body size, timeout, and CORS annotations and confirmed their rendered directives directly inside `/etc/nginx/nginx.conf` on the controller pod.
