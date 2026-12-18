# Kubernetes Microservices E-Commerce Platform

A cloud-native, full-stack e-commerce demonstration built around independently deployable Node.js services and a React frontend. The platform is containerized with Docker and designed to run on Kubernetes, with NGINX Ingress for HTTP routing, MySQL for persistent relational data, Redis for cache/cart use cases, and Prometheus/Grafana for observability.

> **Project scope:** This is a portfolio and learning project demonstrating production-style patterns. It is not a claim of production certification. The payment workflow is simulated; do not use real card details or process real payments.

## Architecture

![Kubernetes Microservices E-Commerce Platform architecture](docs/architecture.webp)

### Request flow

1. A user opens the storefront in a browser.
2. DNS (Route 53 is optional) resolves the application hostname.
3. An AWS Load Balancer forwards traffic to the NGINX Ingress Controller.
4. NGINX routes `/` to the React frontend and `/api` to the API Gateway.
5. The API Gateway routes requests to the appropriate backend service.
6. Services use MySQL and/or Redis as required.
7. The response returns through the API Gateway to the frontend.
8. Prometheus collects metrics and Grafana visualizes dashboards.

## Technology stack

| Area | Technologies |
|---|---|
| Frontend | React, Vite, NGINX |
| Backend | Node.js, Express.js, REST APIs |
| Microservices | API Gateway, Auth, User, Product, Inventory, Cart, Order, Payment, Shipping, Notification, Review |
| Containers | Docker |
| Orchestration | Kubernetes, kOps |
| Networking | NGINX Ingress Controller, AWS Load Balancer, ClusterIP Services |
| Data | MySQL, StatefulSet, PersistentVolumeClaim, Amazon EBS (on AWS) |
| Cache | Redis |
| Configuration | ConfigMaps, Kubernetes Secrets |
| Observability | Prometheus, Grafana, Prometheus ServiceMonitor (optional) |

## Microservices

| Component | Responsibility |
|---|---|
| Frontend | Product browsing, search, categories, cart, order UI |
| API Gateway | Central API entry point and request routing |
| Auth Service | Registration, login, token validation |
| User Service | User profile operations |
| Product Service | Product catalogue and product management |
| Inventory Service | Product stock operations |
| Cart Service | Cart operations and Redis-backed data |
| Order Service | Order creation and orchestration |
| Payment Service | Simulated payment result handling |
| Shipping Service | Shipment/tracking workflow demonstration |
| Notification Service | Order notification workflow demonstration |
| Review Service | Product review operations |

## Repository layout

```text
.
├── .github/workflows/       # CI validation
├── database/init.sql        # MySQL schema and sample catalogue
├── docs/                    # Architecture and operational guides
├── frontend/                # React + Vite + NGINX container
├── k8s/                     # Kubernetes manifests
├── scripts/                 # Build, deploy, and verification helpers
├── services/                # API Gateway and backend microservices
├── .dockerignore
├── .env.example
├── .gitignore
└── README.md
```

## Prerequisites

For local development:
- Git
- Node.js 20 or later and npm
- Docker Engine/Desktop

For Kubernetes deployment:
- A working Kubernetes cluster and `kubectl`
- Docker Hub (or another container registry) account
- NGINX Ingress Controller installed in the cluster
- A default StorageClass for MySQL's PersistentVolumeClaim
- Metrics Server if you want CPU-based HorizontalPodAutoscaler behavior
- On AWS, an appropriate EBS CSI driver and StorageClass for EBS-backed volumes

For a kOps-on-AWS cluster, ensure the cluster's storage integration and IAM permissions are configured before deploying the MySQL StatefulSet.

## Quick start: local frontend

```bash
cd frontend
npm install
npm run dev
```

The Vite development server prints the local URL. The full application requires the backend services, MySQL, and Redis to be running as well; the Kubernetes deployment is the intended integrated environment.

## Build and publish container images

1. Create a Docker Hub repository namespace/account and authenticate:

```bash
docker login
```

2. From the repository root, set your registry username and image tag:

```bash
export DOCKER_USER="YOUR_DOCKERHUB_USERNAME"
export IMAGE_TAG="v1"
./scripts/build-push.sh
```

The script builds and pushes images for the API Gateway, ten backend services, and frontend. It also updates the image namespace in `k8s/backend.yaml` and `k8s/frontend.yaml`.

Use a new tag for each release (for example `v1.0.1`) rather than overwriting a tag that is already deployed.

## Deploy to Kubernetes

### 1. Configure credentials

Copy the example manifest and edit it locally:

```bash
cp k8s/mysql-secret.example.yaml k8s/mysql-secret.yaml
```

Replace both placeholder values with strong, unique secrets. Do not commit `k8s/mysql-secret.yaml`; it is excluded by `.gitignore`. For a serious production environment, use an external secret manager or an approved secret-injection workflow instead of storing credentials in a local manifest.

### 2. Confirm cluster prerequisites

```bash
kubectl get nodes
kubectl get storageclass
kubectl get pods -n ingress-nginx
```

The cluster must have a working NGINX Ingress Controller and a StorageClass that can provision the MySQL PVC.

### 3. Deploy the platform

```bash
./scripts/deploy.sh
```

### 4. Check resources

```bash
./scripts/verify.sh
kubectl get pvc -n ecommerce
kubectl describe ingress cloudcart-ingress -n ecommerce
```

Get the Ingress Controller's external address (the service name may vary by installation):

```bash
kubectl get svc -n ingress-nginx
```

Point your DNS record to the external LoadBalancer address and configure TLS before exposing a public deployment.

## Monitoring

The project includes a Prometheus/Grafana monitoring manifest and an optional `ServiceMonitor` manifest. If you use the Prometheus Operator / kube-prometheus-stack, install that stack first and ensure its ServiceMonitor selector matches the labels in `k8s/monitoring-optional.yaml`.

Example Helm installation (optional):

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace
```

Then apply the optional ServiceMonitor only after confirming the Prometheus Operator's release-label selector:

```bash
kubectl apply -f k8s/monitoring-optional.yaml
```

Open Grafana through your approved Ingress or a temporary port-forward. Avoid exposing monitoring dashboards publicly without authentication and TLS.

## Useful Kubernetes commands

```bash
kubectl get all -n ecommerce
kubectl get pods -n ecommerce -o wide
kubectl get ingress -n ecommerce
kubectl get pvc -n ecommerce
kubectl logs -n ecommerce deployment/api-gateway --tail=100
kubectl describe pod <pod-name> -n ecommerce
kubectl rollout status deployment/<deployment-name> -n ecommerce
kubectl rollout restart deployment/<deployment-name> -n ecommerce
kubectl get hpa -n ecommerce
```

## Security notes

- Never commit `.env`, kubeconfig files, private keys, real Secret manifests, tokens, or cloud credentials.
- Kubernetes Secret `stringData` is convenient input syntax; it does not itself encrypt secrets at rest. Configure encryption at rest and RBAC on the cluster.
- Rotate any credential that has ever been committed to a public repository. Deleting it in a later commit does not remove it from Git history.
- Use least-privilege IAM roles and Kubernetes RBAC.
- Add NetworkPolicies and TLS before exposing services to untrusted networks.
- Use image scanning and pinned image versions/digests for release workflows.
- The demo payment service is not a PCI-compliant payment integration.

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md) and [docs/deployment-guide.md](docs/deployment-guide.md).

## Roadmap

- Add automated unit and integration tests for every service.
- Add CI/CD workflows for build, scan, publish, and controlled deployment.
- Add centralized logs and distributed tracing.
- Add Kubernetes NetworkPolicies, RBAC hardening, and external secret management.
- Add TLS automation and production-grade ingress policies.

## Author

**Mukul Ranjan**  
Cloud & DevOps | AWS | Kubernetes | Docker | Infrastructure Automation

- GitHub: [mukulranjan27](https://github.com/mukulranjan27)

## License

Released under the [MIT License](LICENSE).
