# ── Dev environment – outputs ─────────────────────────────────────────────────
#
# These values are printed after `terraform apply` and can be read via
# `terraform output <name>` for use in CI/CD pipelines or runbooks.

output "ecr_repository_url" {
  description = "Base ECR URL (without tag) for the application image."
  value       = local.ecr_repository_url
}

output "eks_cluster_name" {
  description = "Name of the provisioned EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_service_name" {
  description = "Name of the Kubernetes Service for the web-app (managed by ArgoCD)."
  value       = "web-app"
}

output "eks_lb_dns_name" {
  description = "DNS name of the EKS-side load balancer. Managed by ArgoCD; check the Service resource directly."
  value       = "managed-by-argocd"
}

output "ecs_cluster_name" {
  description = "Name of the provisioned ECS cluster."
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service running the Fargate tasks."
  value       = module.ecs.service_name
}

output "ecs_alb_dns_name" {
  description = "Public DNS name of the ECS Application Load Balancer."
  value       = module.ecs.alb_dns_name
}

output "cloudwatch_dashboard_name" {
  description = "Name of the CloudWatch operations dashboard."
  value       = module.monitoring.dashboard_name
}

output "argocd_namespace" {
  description = "Kubernetes namespace where ArgoCD is installed."
  value       = module.argocd.namespace
}

output "argocd_application_name" {
  description = "Name of the ArgoCD Application resource syncing the web-app manifests."
  value       = module.argocd.application_name
}
