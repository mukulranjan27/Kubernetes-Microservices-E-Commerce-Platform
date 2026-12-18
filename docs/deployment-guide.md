# Deployment Guide

This guide expands the deployment steps in the repository README.

## Cluster checklist

- `kubectl` points to the intended cluster and namespace.
- Worker nodes are Ready and have enough CPU/memory for the workloads.
- NGINX Ingress Controller is installed.
- A default StorageClass exists for the MySQL PVC. On AWS, confirm EBS CSI driver and IAM permissions.
- Docker images are published and image references in the manifests point to your registry namespace.
- Metrics Server is installed if you intend to use HPA.

## Publish images

```bash
docker login
export DOCKER_USER="YOUR_DOCKERHUB_USERNAME"
export IMAGE_TAG="v1"
./scripts/build-push.sh
```

## Create a local Secret manifest

```bash
cp k8s/mysql-secret.example.yaml k8s/mysql-secret.yaml
# Edit k8s/mysql-secret.yaml and set strong unique values.
```

Keep the real manifest out of Git. Verify with:

```bash
git status --short
```

## Apply resources

```bash
./scripts/deploy.sh
```

The script applies the namespace, MySQL Secret, MySQL ConfigMap/StatefulSet, Redis, application deployments/services, and Ingress. It waits for the MySQL StatefulSet before applying the application tier.

## Verify

```bash
./scripts/verify.sh
kubectl get pvc -n ecommerce
kubectl describe ingress cloudcart-ingress -n ecommerce
```

## Roll back an application deployment

```bash
kubectl rollout history deployment/<deployment-name> -n ecommerce
kubectl rollout undo deployment/<deployment-name> -n ecommerce
```

Do not delete a database PVC as a routine troubleshooting step. PVC deletion can permanently destroy the database contents.
