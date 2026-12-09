#!/bin/bash
set -euo pipefail

# Wait until Kubernetes API is ready
until kubectl get nodes >/dev/null 2>&1; do
  sleep 2
done

# Install ingress-nginx baremetal controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.12.0/deploy/static/provider/baremetal/deploy.yaml

# Wait for ingress-nginx controller pod and admission webhook to be ready
kubectl -n ingress-nginx wait --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s
sleep 5

# Create application namespace and backend ConfigMaps
kubectl create namespace shop-prod

kubectl -n shop-prod create configmap catalog-html \
  --from-literal=index.html="Catalog Service v1"

kubectl -n shop-prod create configmap checkout-html \
  --from-literal=index.html="Checkout Service v1" \
  --from-literal=health="Checkout OK"

# Deploy catalog and checkout backends + broken Service + broken Ingress
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog-deploy
  namespace: shop-prod
spec:
  replicas: 2
  selector:
    matchLabels:
      app: catalog
      tier: backend
  template:
    metadata:
      labels:
        app: catalog
        tier: backend
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: catalog-html
---
apiVersion: v1
kind: Service
metadata:
  name: catalog-svc
  namespace: shop-prod
spec:
  selector:
    app: catalog-v2
    tier: backend
  ports:
  - name: http
    port: 80
    targetPort: 8080
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-deploy
  namespace: shop-prod
spec:
  replicas: 1
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: html
          mountPath: /usr/share/nginx/html
      volumes:
      - name: html
        configMap:
          name: checkout-html
---
apiVersion: v1
kind: Service
metadata:
  name: checkout-svc
  namespace: shop-prod
spec:
  selector:
    app: checkout
  ports:
  - name: http
    port: 80
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: legacy-shop-ingress
  namespace: shop-prod
spec:
  rules:
  - host: shop.local
    http:
      paths:
      - path: /catalog
        pathType: Prefix
        backend:
          service:
            name: catalog-svc
            port:
              number: 80
      - path: /checkout
        pathType: Prefix
        backend:
          service:
            name: checkout-svc
            port:
              number: 80
EOF

kubectl -n shop-prod wait --for=condition=available deployment --all --timeout=120s
