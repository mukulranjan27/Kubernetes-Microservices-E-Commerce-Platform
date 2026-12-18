#!/usr/bin/env bash
set -euo pipefail
NAMESPACE="${NAMESPACE:-ecommerce}"
kubectl get pods -n "$NAMESPACE" -o wide
kubectl get services -n "$NAMESPACE"
kubectl get ingress -n "$NAMESPACE"
kubectl get hpa -n "$NAMESPACE" || true
kubectl get endpoints -n "$NAMESPACE"
echo "Recent API Gateway logs:"
kubectl logs -n "$NAMESPACE" deployment/api-gateway --tail=30 || true
