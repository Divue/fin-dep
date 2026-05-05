# DEVOPS_APPROACH.md

How this project was built — a brief walkthrough.

---

## Docker

The application is packaged as a multi-stage Docker image using `node:20-alpine`.

- **Stage 1 (`dependencies`)** — installs only production `npm` packages.
- **Stage 2 (final)** — copies `node_modules` from stage 1, then copies `server.js` and `index.html`. A non-root `app` user is created and the container runs as that user.

This keeps the final image small and removes build-time tooling from the runtime layer. The image is built by GitHub Actions and pushed to Amazon ECR with two tags: the Git commit SHA and `:latest`.

---

## Kubernetes (K8s)

Manifests live in `k8s/web-app/` and are managed by ArgoCD — Terraform does not apply them directly.

- **`deployment.yaml`** — 2 replicas with rolling update (`maxSurge: 1`, `maxUnavailable: 0`). Liveness and readiness probes hit `/api/health`. The `image:` field is patched by CI on every build.
- **`service.yaml`** — `LoadBalancer` type with `internet-facing` annotation so AWS provisions an external ALB.
- **`hpa.yaml`** — scales pods between 2 and 10 replicas at 70% average CPU.
- **`secret.yaml`** — `Opaque` Secret holding DB connection details, mounted via `envFrom`.

---

## Terraform

Terraform is structured as reusable child modules called from environment-specific root modules.

```
terraform/
├── environments/dev/   ← entry point (main.tf, variables.tf, outputs.tf, versions.tf)
├── environments/prod/  ← same shape, different defaults and CIDR
└── modules/
    ├── network/
    ├── eks/
    ├── ecs/
    ├── argocd/
    └── monitoring/
```

Key patterns used:
- `locals` for derived values (base name, ECR URL, image URI) so they are computed once.
- `coalesce()` to allow optional overrides of cluster and repo names.
- `common_tags` map threaded through every module for consistent tagging.
- Remote state via S3 + DynamoDB lock (optional, configured via `backend.tf.example`).

Providers (`aws`, `kubernetes`, `helm`) are pinned with `~>` constraints and authenticate to EKS using the `aws eks get-token` exec plugin — no static credentials stored.

---

## Networking

One VPC per environment with non-overlapping CIDRs (`10.20.0.0/16` dev, `10.30.0.0/16` prod).

- **2 public subnets** — ALBs and the NAT gateway reside here. Tagged `kubernetes.io/role/elb=1` for the AWS load-balancer controller.
- **2 private subnets** — ECS Fargate tasks and EKS nodes run here. Tagged `kubernetes.io/role/internal-elb=1`.
- **1 NAT gateway** — placed in public subnet 1; private resources use it for outbound traffic (ECR pulls, Secrets Manager).
- **Route tables** — public → Internet Gateway, private → NAT gateway.

---

## EKS

- Managed EKS cluster with all five control-plane log types forwarded to CloudWatch.
- Managed node group: `t3.small`, ON_DEMAND, 1–2 nodes with rolling update (`maxUnavailable: 1`).
- Two IAM roles: one for the cluster control plane (`eks.amazonaws.com`), one for EC2 nodes with four required policies attached.
- `amazon-cloudwatch-observability` EKS add-on installed after the node group is ready — deploys CloudWatch agent and Fluent Bit as DaemonSets.

---

## ECS

- ECS Fargate cluster with Container Insights enabled.
- ALB placed in public subnets; Fargate tasks placed in private subnets — two security groups enforce this boundary (ALB SG → task SG on the container port only).
- Task definition: 256 CPU / 512 MiB, `awslogs` log driver, DB env vars from plain environment variables, DB password from Secrets Manager (`valueFrom`).
- Rolling deployment: `minimum_healthy_percent = 100`, `maximum_percent = 200`.
- Application Auto Scaling: target-tracking on `ECSServiceAverageCPUUtilization` at 70%, max 5 tasks.

---

## ArgoCD

ArgoCD is installed into the `argocd` namespace on EKS via the official Helm chart (v7.8.2), pinned for reproducibility.

- Non-essential components disabled (`dex`, `notifications`, `applicationSet`) to reduce footprint on `t3.small` nodes.
- Server runs in insecure mode (no TLS) — accessible only via `kubectl port-forward`.
- An `argocd-apps` Helm release creates the `web-app` Application CRD pointing at `k8s/web-app` on the `main` branch.
- Sync policy: `automated` with `prune: true` and `selfHeal: true` — the cluster always converges to the Git state.
- A `terraform_data` resource passes the node group ID as a dependency anchor so ArgoCD is never installed before nodes exist.

---

## Monitoring

All observability is implemented through Amazon CloudWatch.

**Alarms (4 total):**

| Alarm | Trigger |
|---|---|
| `ecs-high-cpu` | ECS average CPU > 80% for 2 × 5-min periods |
| `ecs-high-memory` | ECS average memory > 80% for 2 × 5-min periods |
| `ecs-unhealthy-targets` | ALB unhealthy host count > 0 for 2 × 1-min periods |
| `eks-nodegroup-low-capacity` | ASG in-service instances < min_nodes for 2 × 5-min periods |

Alarm actions are configurable SNS ARNs (empty by default).

**Dashboard (`<name>-ops`):** Three time-series widgets — ECS CPU/memory, ALB target health, EKS node group capacity.

**Log groups:**
- `/ecs/<name>` — ECS container stdout/stderr (retention configurable).
- `/aws/eks/<cluster>/cluster` — EKS control-plane logs.

---

## CI/CD (GitHub Actions)

Two workflows:

**`build-and-push.yml`** — triggers on push to `main`:
1. Authenticates to AWS via OIDC (no stored credentials).
2. Creates the ECR repository if it does not exist.
3. Builds the Docker image and pushes `:<sha>` and `:latest`.
4. Patches `k8s/web-app/deployment.yaml` with the new image URI and commits back to `main` (`[skip ci]`).
5. ArgoCD detects the Git change and rolls out to EKS.

**`terraform-plan.yml`** — triggers on pull requests that touch `terraform/**`:
1. Authenticates to AWS via OIDC.
2. Runs `terraform fmt -check`, `validate`, and `plan` as a PR gate.
