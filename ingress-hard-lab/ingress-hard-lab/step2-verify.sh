#!/bin/bash
set -euo pipefail

HTTP_PORT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')

R1=$(curl -sS --max-time 5 -H "Host: shop.local" "http://127.0.0.1:${HTTP_PORT}/checkout" || true)
if [ "$R1" != "Checkout Service v1" ]; then
  echo "Expected 'Checkout Service v1' from /checkout, got: '$R1'"
  exit 1
fi

R2=$(curl -sS --max-time 5 -H "Host: shop.local" "http://127.0.0.1:${HTTP_PORT}/checkout/health" || true)
if [ "$R2" != "Checkout OK" ]; then
  echo "Expected 'Checkout OK' from /checkout/health, got: '$R2'"
  exit 1
fi

R3=$(curl -sS --max-time 5 -H "Host: shop.local" "http://127.0.0.1:${HTTP_PORT}/catalog" || true)
if [ "$R3" != "Catalog Service v1" ]; then
  echo "Expected 'Catalog Service v1' from /catalog, got: '$R3'"
  exit 1
fi
