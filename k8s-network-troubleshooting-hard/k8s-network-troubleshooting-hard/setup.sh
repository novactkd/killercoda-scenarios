#!/bin/bash
set -euo pipefail

# Wait until Kubernetes API is ready
until kubectl get nodes >/dev/null 2>&1; do
  sleep 2
done

# 1. Inject realistic CoreDNS misconfiguration (wrong cluster domain + dead upstream forwarder)
kubectl -n kube-system get cm coredns -o yaml | \
  sed 's/cluster\.local/cluster.corp/g' | \
  sed 's|forward \. /etc/resolv\.conf|forward . 127.0.0.1:5353|g' | \
  kubectl apply -f -

kubectl -n kube-system rollout restart deployment/coredns
kubectl -n kube-system rollout status deployment/coredns --timeout=90s

# 2. Create namespaces
kubectl create namespace fin-core
kubectl create namespace audit-ops
kubectl label namespace audit-ops env=security

# 3. Create NGINX server configs for api-gateway (8080) and ledger (9090)
kubectl -n fin-core create configmap api-gateway-conf --from-literal=default.conf='server {
  listen 8080;
  location / {
    default_type text/plain;
    return 200 "API-GATEWAY-200\n";
  }
}'

kubectl -n fin-core create configmap ledger-conf --from-literal=default.conf='server {
  listen 9090;
  location / {
    default_type text/plain;
    return 200 "LEDGER-DB-200\n";
  }
}'

# 4. Deploy workloads and intentionally broken Services in fin-core
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: fin-core
spec:
  replicas: 1
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
      - name: client
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-gateway
  namespace: fin-core
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api-gateway
      tier: middleware
  template:
    metadata:
      labels:
        app: api-gateway
        tier: middleware
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 8080
        volumeMounts:
        - name: conf
          mountPath: /etc/nginx/conf.d/default.conf
          subPath: default.conf
      volumes:
      - name: conf
        configMap:
          name: api-gateway-conf
---
apiVersion: v1
kind: Service
metadata:
  name: api-gateway-svc
  namespace: fin-core
spec:
  type: ClusterIP
  selector:
    app: api-gw-legacy
    tier: middleware
  ports:
  - name: http
    port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger
  namespace: fin-core
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ledger
      tier: data
  template:
    metadata:
      labels:
        app: ledger
        tier: data
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 9090
        volumeMounts:
        - name: conf
          mountPath: /etc/nginx/conf.d/default.conf
          subPath: default.conf
      volumes:
      - name: conf
        configMap:
          name: ledger-conf
---
apiVersion: v1
kind: Service
metadata:
  name: ledger-svc
  namespace: fin-core
spec:
  type: ClusterIP
  selector:
    app: ledger
  ports:
  - name: http
    port: 9090
    targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: gateway-public-svc
  namespace: fin-core
spec:
  type: ClusterIP
  selector:
    app: api-gateway
  ports:
  - name: http
    port: 80
    targetPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: rogue-pod
  namespace: fin-core
  labels:
    app: rogue
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
---
apiVersion: v1
kind: Pod
metadata:
  name: auditor
  namespace: audit-ops
  labels:
    role: compliance-scanner
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
---
apiVersion: v1
kind: Pod
metadata:
  name: intern-pod
  namespace: audit-ops
  labels:
    role: intern
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
EOF

kubectl -n fin-core wait --for=condition=available deployment --all --timeout=120s
kubectl -n fin-core wait --for=condition=ready pod/rogue-pod --timeout=120s
kubectl -n audit-ops wait --for=condition=ready pod --all --timeout=120s
