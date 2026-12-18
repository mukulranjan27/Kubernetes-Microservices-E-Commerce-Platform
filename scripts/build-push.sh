#!/bin/bash
set -euo pipefail
DOCKER_USER="${DOCKER_USER:-YOUR_DOCKERHUB_USERNAME}"
IMAGE_TAG="${IMAGE_TAG:-v1}"
if [[ -z "$DOCKER_USER" || "$DOCKER_USER" == "YOUR_DOCKERHUB_USERNAME" ]]; then
  echo "Set DOCKER_USER to your Docker Hub username before building." >&2
  exit 1
fi
SERVICES=(api-gateway auth-service user-service product-service inventory-service cart-service order-service payment-service shipping-service notification-service review-service)
for svc in "${SERVICES[@]}"; do
  echo "Building $svc"
  docker build --no-cache -t "$DOCKER_USER/cloudcart-$svc:$IMAGE_TAG" "services/$svc"
  docker push "$DOCKER_USER/cloudcart-$svc:$IMAGE_TAG"
done
echo "Building frontend"
docker build --no-cache -t "$DOCKER_USER/cloudcart-frontend:$IMAGE_TAG" frontend
docker push "$DOCKER_USER/cloudcart-frontend:$IMAGE_TAG"

# Replace image placeholders in Kubernetes manifests with the selected registry namespace.
sed -i -E "s/YOUR_DOCKERHUB_USERNAME/${DOCKER_USER}/g; s|(cloudcart-[a-z-]+:)[^[:space:]]+|\\1${IMAGE_TAG}|g" k8s/backend.yaml k8s/frontend.yaml
