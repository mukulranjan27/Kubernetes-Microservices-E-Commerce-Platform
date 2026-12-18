#!/bin/bash
set -euo pipefail
kubectl apply -f k8s/namespace.yaml
if [ ! -f k8s/mysql-secret.yaml ]; then
  echo "Missing k8s/mysql-secret.yaml. Copy mysql-secret.example.yaml, set strong values, and keep the real file untracked." >&2
  exit 1
fi
kubectl apply -f k8s/mysql-secret.yaml
kubectl apply -f k8s/mysql-configmap.yaml
kubectl apply -f k8s/mysql.yaml
kubectl apply -f k8s/redis.yaml
kubectl rollout status statefulset/mysql -n "${NAMESPACE:-ecommerce}" --timeout=180s
kubectl apply -f k8s/backend.yaml
kubectl apply -f k8s/frontend.yaml
kubectl apply -f k8s/ingress.yaml
kubectl get pods -n "${NAMESPACE:-ecommerce}"
kubectl get svc -n "${NAMESPACE:-ecommerce}"
kubectl get ingress -n "${NAMESPACE:-ecommerce}"
