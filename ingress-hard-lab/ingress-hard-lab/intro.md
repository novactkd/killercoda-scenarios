# Hard Kubernetes Ingress: Troubleshooting, Path Rewriting & TLS

This lab is intentionally **manual**—no one-click execution blocks are provided—so you can build real CKA/CKAD command fluency by inspecting cluster state, writing/patching manifests, and verifying traffic with `curl`.

An e-commerce stack has been pre-deployed into the `shop-prod` namespace behind an `ingress-nginx` controller, but routing is broken and security hardening is incomplete.

### What You Will Practice

1. **Diagnose & Repair Broken Ingress Routing:** Troubleshoot missing `IngressClass` bindings, empty Service `Endpoints`, and port mismatches.
2. **Regex Path Rewriting:** Prevent `404 Not Found` errors when routing subpaths (`/checkout/...`) to backends expecting `/`.
3. **Host-Based Routing & TLS Termination:** Generate an X.509 certificate, create a `kubernetes.io/tls` Secret, and expose `https://admin.shop.local`.
4. **Controller Hardening & Deep Verification:** Tune payload size and upstream timeout annotations and inspect the live generated `/etc/nginx/nginx.conf` inside the controller pod.

Wait ~30 seconds for `setup.sh` to finish installing `ingress-nginx`, then click **Start**.
