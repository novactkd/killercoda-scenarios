#!/bin/bash
set -euo pipefail

kubectl -n kube-system rollout status deployment/coredns --timeout=30s >/dev/null

kubectl -n fin-core exec deploy/frontend -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1
kubectl -n fin-core exec deploy/frontend -- nslookup api-gateway-svc.fin-core.svc.cluster.local >/dev/null 2>&1
