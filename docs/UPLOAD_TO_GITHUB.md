# Publish this project to GitHub

The repository folder is ready to upload. From inside the extracted project folder, run:

```bash
git init
git branch -M main
git add .
git status
```

Review the staged files. Confirm that `k8s/mysql-secret.yaml`, `.env`, kubeconfig files, private keys, and cloud credentials are not staged. Then run:

```bash
git commit -m "Initial commit: Kubernetes microservices e-commerce platform"
git remote add origin https://github.com/mukulranjan27/kubernetes-microservices-e-commerce-platform.git
git push -u origin main
```

Create the GitHub repository first with the exact name `kubernetes-microservices-e-commerce-platform`. Do not initialize it with a README, license, or `.gitignore`, because these are already included here.

Before building/pushing Docker images, set `DOCKER_USER` to your Docker Hub username. Your GitHub username and Docker Hub username do not have to be the same.
