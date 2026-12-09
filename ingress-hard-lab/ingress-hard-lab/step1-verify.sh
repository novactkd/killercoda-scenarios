#!/bin/bash
set -euo pipefail

HTTP_PORT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
test -n "$HTTP_PORT"

ING_CLASS=$(kubectl -n shop-prod get ingress legacy-shop-ingress -o jsonpath='{.spec.ingressClassName}')
if [ "$ING_CLASS" != "nginx" ]; then
  echo "legacy-shop-ingress does not have spec.ingressClassName set to nginx"
  exit 1
fi

RESP=$(curl -sS --max-time 5 -H "Host: shop.local" "http://127.0.0.1:${HTTP_PORT}/catalog" || true)
if [ "$RESP" != "Catalog Service v1" ]; then
  echo "Expected 'Catalog Service v1' from /catalog, got: '$RESP'"
  exit 1
fi
