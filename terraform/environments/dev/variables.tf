variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project identifier used as a resource name prefix."
  type        = string
  default     = "web-app"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "ecr_repository_name" {
  description = "ECR repository name. Defaults to project_name if empty."
  type        = string
  default     = "web-app"
}

variable "image_tag" {
  description = "Docker image tag to deploy."
  type        = string
  default     = "latest"
}

variable "eks_cluster_name" {
  description = "EKS cluster name override."
  type        = string
  default     = "web-app-eks"
}

variable "ecs_cluster_name" {
  description = "ECS cluster name override."
  type        = string
  default     = "web-app-ecs"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the dev VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_ingress_cidrs" {
  description = "CIDRs allowed to reach the ECS ALB on port 80."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "eks_public_access_cidrs" {
  description = "CIDRs allowed to reach the EKS public API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "container_port" {
  description = "Port the application container listens on."
  type        = number
  default     = 3000
}

variable "ecs_desired_count" {
  description = "Desired number of Fargate task replicas."
  type        = number
  default     = 1
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for the EKS node group."
  type        = list(string)
  default     = ["t3.small"]
}

variable "eks_desired_nodes" {
  description = "Initial desired number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "eks_min_nodes" {
  description = "Minimum number of EKS worker nodes."
  type        = number
  default     = 1
}

variable "eks_max_nodes" {
  description = "Maximum number of EKS worker nodes."
  type        = number
  default     = 2
}

variable "log_retention_days" {
  description = "Days to retain logs in CloudWatch."
  type        = number
  default     = 14
}

variable "alarm_actions" {
  description = "SNS topic ARNs to notify on alarm state changes."
  type        = list(string)
  default     = []
}

variable "argocd_git_repo_url" {
  description = "Git repository URL ArgoCD watches for manifests."
  type        = string
  default     = "https://github.com/Divue/fin-dep.git"
}

variable "argocd_app_path" {
  description = "Path within the repo where Kubernetes manifests live."
  type        = string
  default     = "k8s/web-app"
}

variable "db_host" {
  description = "PostgreSQL hostname. Leave empty until RDS is provisioned."
  type        = string
  default     = ""
}

variable "db_name" {
  description = "PostgreSQL database name."
  type        = string
  default     = "webapp"
}

variable "db_user" {
  description = "PostgreSQL username."
  type        = string
  default     = "app_user"
}

variable "db_password_secret_arn" {
  description = "Secrets Manager ARN for the DB password. Leave empty to skip."
  type        = string
  default     = ""
}
