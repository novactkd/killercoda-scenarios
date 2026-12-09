## Lab Complete: Kubernetes Networking & Microsegmentation Verified

You resolved a multi-layer CKA/CKAD networking scenario from end to end:

- **Cluster DNS Recovery:** Diagnosed why `Running` CoreDNS pods failed all lookups, repaired the `cluster.local` zone and upstream forwarder in `cm/coredns`, and forced a rollout restart.
- **Service & NodePort Debugging:** Fixed broken label selectors, silent `targetPort` mismatches where `Endpoints` appeared healthy, and external `NodePort` (`30880`) exposure.
- **Zero-Trust NetworkPolicies:** Applied default-deny `Ingress` and `Egress` isolation while preserving CoreDNS resolution (`53/UDP` & `53/TCP`) and strict tier-to-tier traffic flows.
- **Cross-Namespace Selectors:** Combined `namespaceSelector` and `podSelector` in a single peer rule (`AND` semantics) to permit `auditor` while blocking `intern-pod` in the same namespace.
