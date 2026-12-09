# Hard Kubernetes Networking: CoreDNS, Services & Zero-Trust NetworkPolicies

This lab simulates a multi-tier **CKA / CKAD exam-level networking outage** and security hardening task. No one-click execution blocks are provided—diagnose issues using `kubectl`, `nslookup`, `wget`, and `curl`, and author or patch the required YAML manifests directly.

### Environment Architecture

- **`fin-core` namespace:** Hosts a 3-tier chain (`frontend` → `api-gateway` → `ledger`) plus an unauthorized `rogue-pod`.
- **`audit-ops` namespace (labeled `env=security`):** Hosts `auditor` (`role=compliance-scanner`) and `intern-pod` (`role=intern`).

### Exam Objectives

1. **Cluster DNS Recovery:** Diagnose why CoreDNS pods appear `Running` while all internal and external DNS queries fail.
2. **Service & NodePort Repair:** Fix selector mismatches, silent `targetPort` misconfigurations (where `Endpoints` still exist), and external `NodePort` routing.
3. **Zero-Trust Microsegmentation:** Implement default-deny Ingress/Egress `NetworkPolicy` isolation and selectively allow application flows and DNS egress.
4. **Cross-Namespace Selectors:** Grant access from a specific pod label in a specific namespace (`AND` logic) without opening access to other pods in that namespace.

Wait ~25 seconds for `setup.sh` to finish initializing the workloads, then click **Start**.
