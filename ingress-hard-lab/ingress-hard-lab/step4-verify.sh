#!/bin/bash
set -euo pipefail

BODY_SIZE=$(kubectl -n shop-prod get ingress legacy-shop-ingress -o jsonpath='{.metadata.annotations.nginx\.ingress\.kubernetes\.io/proxy-body-size}')
READ_TO=$(kubectl -n shop-prod get ingress legacy-shop-ingress -o jsonpath='{.metadata.annotations.nginx\.ingress\.kubernetes\.io/proxy-read-timeout}')
SEND_TO=$(kubectl -n shop-prod get ingress legacy-shop-ingress -o jsonpath='{.metadata.annotations.nginx\.ingress\.kubernetes\.io/proxy-send-timeout}')
CORS=$(kubectl -n shop-prod get ingress legacy-shop-ingress -o jsonpath='{.metadata.annotations.nginx\.ingress\.kubernetes\.io/enable-cors}')

[ "$BODY_SIZE" = "10m" ]
[ "$READ_TO" = "120" ]
[ "$SEND_TO" = "120" ]
[ "$CORS" = "true" ]

NGINX_CONF=$(kubectl -n ingress-nginx exec deploy/ingress-nginx-controller -- cat /etc/nginx/nginx.conf)
echo "$NGINX_CONF" | grep -q "client_max_body_size 10m;"
echo "$NGINX_CONF" | grep -q "proxy_read_timeout 120s;"
