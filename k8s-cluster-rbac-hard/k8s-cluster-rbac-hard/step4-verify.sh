#!/bin/bash
set -euo pipefail

kubectl -n payments-prod rollout status deployment/checkout-api --timeout=45s >/dev/null

EP=$(kubectl -n payments-prod get ep checkout-api-svc -o jsonpath='{.subsets[0].addresses[0].ip}')
if [ -z "$EP" ]; then
  echo "endpoints/checkout-api-svc has no ready addresses"
  exit 1
fi
