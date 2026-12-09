#!/bin/bash
set -euo pipefail

HTTPS_PORT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==443)].nodePort}')
test -n "$HTTPS_PORT"

SECRET_TYPE=$(kubectl -n shop-prod get secret admin-tls-secret -o jsonpath='{.type}')
if [ "$SECRET_TYPE" != "kubernetes.io/tls" ]; then
  echo "admin-tls-secret must be of type kubernetes.io/tls"
  exit 1
fi

STATUS_CODE=$(curl -k -s -o /dev/null -w "%{http_code}" --max-time 5 \
  --resolve "admin.shop.local:${HTTPS_PORT}:127.0.0.1" \
  "https://admin.shop.local:${HTTPS_PORT}/" || true)

if [ "$STATUS_CODE" != "200" ]; then
  echo "Expected HTTP 200 from https://admin.shop.local:${HTTPS_PORT}/, got: $STATUS_CODE"
  exit 1
fi

CERT_SUBJECT=$(echo | openssl s_client -servername admin.shop.local -connect "127.0.0.1:${HTTPS_PORT}" 2>/dev/null | openssl x509 -noout -subject || true)
echo "$CERT_SUBJECT" | grep -q "admin.shop.local"
