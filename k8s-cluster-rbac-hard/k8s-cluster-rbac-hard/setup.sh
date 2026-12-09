#!/bin/bash
set -euo pipefail

# Wait for API server and node readiness before staging workloads
until kubectl get nodes >/dev/null 2>&1; do
  sleep 2
done
kubectl wait --for=condition=Ready node --all --timeout=120s

# 1. Create target namespace and RBAC resources (intentionally misconfigured)
kubectl create namespace payments-prod

cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: deploy-bot
  namespace: payments-prod
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deploy-manager
  namespace: payments-prod
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deploy-bot-rb
  namespace: payments-prod
subjects:
- kind: User
  name: deploy-bot
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: deploy-manager
  apiGroup: rbac.authorization.k8s.io
EOF

# 2. Pre-pull nginx:alpine and create batch-worker deployment (will become Pending after scheduler break)
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch-worker
  namespace: payments-prod
spec:
  replicas: 2
  selector:
    matchLabels:
      app: batch-worker
  template:
    metadata:
      labels:
        app: batch-worker
    spec:
      containers:
      - name: worker
        image: nginx:alpine
        ports:
        - containerPort: 80
EOF

kubectl -n payments-prod rollout status deployment/batch-worker --timeout=120s

# 3. Create Secret + broken checkout-api Deployment & Service (Step 4 target)
kubectl -n payments-prod create secret generic payments-db-secret \
  --from-literal=db_password='SuperSecretPass2026!'

cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: payments-prod
spec:
  replicas: 1
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
      - name: api
        image: nginx:alpine
        ports:
        - containerPort: 80
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: payments-db-secret
              key: DB_PASSWORD
        readinessProbe:
          httpGet:
            path: /healthz
            port: 8080
          initialDelaySeconds: 2
          periodSeconds: 3
---
apiVersion: v1
kind: Service
metadata:
  name: checkout-api-svc
  namespace: payments-prod
spec:
  selector:
    app: checkout-api
  ports:
  - name: http
    port: 80
    targetPort: 80
EOF

# 4. Break kube-scheduler static pod manifest and delete batch-worker pods so replacements stay Pending
sed -i 's|--kubeconfig=/etc/kubernetes/scheduler.conf|--kubeconfig=/etc/kubernetes/scheduler-broken.conf|g' /etc/kubernetes/manifests/kube-scheduler.yaml
sleep 5
kubectl -n payments-prod delete pod -l app=batch-worker --grace-period=0 --force >/dev/null 2>&1 || true

# 5. Break kubelet clientCAFile path and restart kubelet so node transitions to NotReady
sed -i 's|clientCAFile: /etc/kubernetes/pki/ca.crt|clientCAFile: /etc/kubernetes/pki/ca-missing.crt|g' /var/lib/kubelet/config.yaml
systemctl restart kubelet --no-block || true
