#!/bin/bash
set -euo pipefail

kubectl -n kube-system wait --for=condition=Ready pod -l component=kube-scheduler --timeout=30s >/dev/null
kubectl -n payments-prod rollout status deployment/batch-worker --timeout=45s >/dev/null
