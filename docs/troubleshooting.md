# Troubleshooting

## Pods show `ImagePullBackOff`

- Confirm the image exists in your registry.
- Check the image name and tag in `k8s/backend.yaml` and `k8s/frontend.yaml`.
- Run `kubectl describe pod <pod-name> -n ecommerce` and inspect Events.
- For private registries, configure an imagePullSecret and reference it in the Pod specs.

## MySQL PVC remains Pending

- Run `kubectl describe pvc -n ecommerce`.
- Check `kubectl get storageclass` and the cluster's CSI provisioner.
- On AWS, confirm EBS CSI is installed, its IAM permissions are valid, and nodes run in supported Availability Zones.

## MySQL pod is not Ready

- Check `kubectl logs mysql-0 -n ecommerce`.
- Check that the `mysql-secret` Secret exists and contains `MYSQL_ROOT_PASSWORD`.
- Check the PVC is Bound and the init ConfigMap is mounted.
- MySQL initialization scripts execute when the data directory is initialized; changing the ConfigMap later does not automatically rerun initialization against an existing database.

## Frontend loads but API requests fail

- Check `kubectl get ingress -n ecommerce` and `kubectl describe ingress cloudcart-ingress -n ecommerce`.
- Check API Gateway logs: `kubectl logs deployment/api-gateway -n ecommerce`.
- Check backend service endpoints: `kubectl get endpoints -n ecommerce`.
- Confirm `/api` is routed to the API Gateway and backend service DNS names/ports match the manifests.

## Pods are restarting

- Run `kubectl describe pod <pod-name> -n ecommerce`.
- Inspect logs with `kubectl logs <pod-name> -n ecommerce --previous`.
- Check resource limits, readiness/liveness probes, environment variables, and database connectivity.

## HPA shows `<unknown>` metrics

- Confirm Metrics Server is installed and healthy.
- Run `kubectl top nodes` and `kubectl top pods -n ecommerce`.
- Confirm CPU requests are defined on target containers.

## Prometheus does not discover services

- Confirm Prometheus Operator is installed if using a ServiceMonitor.
- Check ServiceMonitor labels against the Prometheus selector.
- Check the target Service has the expected `cloudcart-monitor: "true"` label and exposes the metrics port/path.
