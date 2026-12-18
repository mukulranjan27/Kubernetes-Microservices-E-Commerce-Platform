# Security Policy

This repository is a learning and portfolio project. Do not deploy it to production without a security review.

## Reporting a vulnerability

Do not publish credentials, tokens, personal data, or exploit details in a public issue. Contact the repository owner privately through the contact method listed on the GitHub profile.

## Secret handling

- Never commit populated `.env` files, kubeconfig files, private keys, cloud credentials, or `k8s/mysql-secret.yaml`.
- Use `k8s/mysql-secret.example.yaml` only as a template. Replace all placeholder values locally.
- Rotate any secret that has been exposed, even if the corresponding commit was later removed.
- Prefer a managed secret store and least-privilege identities for real environments.
