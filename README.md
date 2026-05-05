# Fintech App Infrastructure

A containerised Node.js application deployed on AWS across two compute planes — **ECS Fargate** and **EKS** — with GitOps delivery, auto-scaling, and CloudWatch observability.

---

## Architecture

```
GitHub Actions (on push → main)
  │  Build & push image to ECR
  │  Patch k8s/web-app/deployment.yaml
  │
  ├──▶ ECS Fargate ──▶ ALB (HTTP:80) ──▶ Express :3000
  └──▶ EKS + ArgoCD ──▶ LoadBalancer SVC ──▶ Express :3000
                │
        CloudWatch Logs, Alarms, Dashboard
```

**Terraform modules**

| Module | Provisions |
|---|---|
| `network` | VPC, 2 public + 2 private subnets, IGW, NAT gateway |
| `eks` | EKS cluster, managed node group, CloudWatch add-on |
| `ecs` | Fargate cluster, ALB, task definition, CPU auto-scaling |
| `argocd` | Argo CD (Helm) + Application CRD syncing `k8s/web-app` |
| `monitoring` | 4 CloudWatch alarms + operations dashboard |

---

## Setup

### 1 — AWS OIDC for GitHub Actions

Add the repository secret:
```
AWS_GITHUB_ACTIONS_ROLE_ARN=arn:aws:iam::<account-id>:role/<role-name>
```

### 2 — Configure variables

```bash
cp terraform/environments/dev/backend.tf.example terraform/environments/dev/backend.tf
# Create terraform.tfvars with your values (git-ignored)
```

### 3 — Provision infrastructure

```bash
cd terraform/environments/dev
terraform init
terraform plan  -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### 4 — Deploy the application

Push to `main`. GitHub Actions will build and push the image to ECR, update the K8s manifest, and ArgoCD will roll it out to EKS automatically.

---

## Usage

```bash
# Deploy a specific image tag
terraform apply -var-file=terraform.tfvars -var "image_tag=<git-sha>"

# Get the ECS ALB endpoint
terraform output ecs_alb_dns_name

# Access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:80

# Health check
curl http://<ecs-alb-dns>/api/health
```

---

## Notes

- RDS is not provisioned yet — DB variables are wired and ready for an `rds` module.
- ECS ALB is HTTP only; add ACM + HTTPS listener for production.
- ArgoCD is only reachable via `kubectl port-forward`.
- One NAT gateway per environment (not HA); add one per AZ for production resilience.
