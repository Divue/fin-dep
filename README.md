# Fintech App Infrastructure

A containerised Node.js application deployed on AWS across two compute planes — **ECS Fargate** and **EKS** — with GitOps delivery, auto-scaling, and CloudWatch observability.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│  Developer                                                              │
│  git push → main                                                        │
└────────────────────────┬────────────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  GitHub Actions                                                         │
│                                                                         │
│  build-and-push.yml              terraform-plan.yml                     │
│  ├─ OIDC auth → AWS              └─ fmt / validate / plan  (on PR)      │
│  ├─ docker build & push ──────────────────────┐                         │
│  └─ patch k8s/web-app/deployment.yaml         │                         │
└──────────────────────────────┬────────────────│─────────────────────────┘
                               │                │ push :sha + :latest
                               │                ▼
                               │         ┌─────────────┐
                               │         │  Amazon ECR │
                               │         │  web-app    │
                               │         └──────┬──────┘
                               │                │ image pull
                               ▼                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  AWS  ap-south-1                                                        │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  VPC  10.20.0.0/16                                                │  │
│  │                                                                   │  │
│  │  Public Subnets (AZ-a, AZ-b)    │  Private Subnets (AZ-a, AZ-b) │  │
│  │  ┌──────────────────────────┐   │  ┌────────────────────────┐   │  │
│  │  │  Internet Gateway (IGW)  │   │  │  ECS Fargate Cluster   │   │  │
│  │  │                          │   │  │                        │   │  │
│  │  │  NAT Gateway             │   │  │  [Task:3000][Task:3000]│   │  │
│  │  │                          │   │  │  Auto Scaling  ≥70%CPU │   │  │
│  │  │  ALB :80 ────────────────┼───┼─▶│                       │   │  │
│  │  │                          │   │  └────────────────────────┘   │  │
│  │  │                          │   │                               │  │
│  │  │  LoadBalancer SVC ◀─────┼───┼──┐  ┌─────────────────────┐   │  │
│  │  └──────────────────────────┘   │  │  │  EKS Cluster        │   │  │
│  │                                 │  └──│  [node] [node]      │   │  │
│  │                                 │     │  [web-app:3000]     │   │  │
│  │                                 │     │  ArgoCD ◀── Git    │   │  │
│  │                                 │     └─────────────────────┘   │  │
│  └────────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  Secrets Manager: DB_PASSWORD ──────────────────▶ ECS Task (valueFrom) │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  CloudWatch                                                       │  │
│  │  Logs:    /ecs/<name>   /aws/eks/<cluster>/cluster                │  │
│  │  Alarms:  ECS CPU · ECS Memory · ALB Unhealthy · EKS Capacity    │  │
│  │  Dashboard: <name>-ops                                            │  │
│  └───────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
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