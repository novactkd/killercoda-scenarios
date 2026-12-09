# Hard Kubernetes Troubleshooting: Node Recovery, Static Pods, RBAC & Probes

This lab simulates a multi-layer **CKA / CKAD exam troubleshooting incident** across node management, control-plane static pods, RBAC authorization, and workload health probes. No auto-run command blocks are included—use `systemctl`, `journalctl`, `crictl`, and `kubectl` manually to diagnose and repair each layer.

### Incident Overview

- **Layer 1 (Node / Kubelet):** The `controlplane` node transitions to `NotReady` because the `kubelet` daemon is failing to start.
- **Layer 2 (Control Plane / Static Pod):** New pods in `payments-prod` (`batch-worker`) remain stuck in `Pending` because `kube-scheduler` is crash-looping.
- **Layer 3 (RBAC Security):** The CI/CD `ServiceAccount` `deploy-bot` in `payments-prod` is denied permission to manage `deployments` and `pods`.
- **Layer 4 (Workload Config & Probes):** `checkout-api` in `payments-prod` fails first with `CreateContainerConfigError` and then fails readiness checks, leaving `checkout-api-svc` with zero endpoints.

Wait ~30 seconds for `setup.sh` to finish staging the environment, then click **Start**.
