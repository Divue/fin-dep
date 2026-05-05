variable "name" {
  description = "Prefix for all ECS and ALB resource names."
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the ECS service and load balancer."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Fargate tasks."
  type        = list(string)
}

variable "public_ingress_cidrs" {
  description = "CIDRs allowed to reach port 80 on the ALB."
  type        = list(string)
}

variable "container_port" {
  description = "Port the application container listens on."
  type        = number
}

variable "image_uri" {
  description = "Full ECR image URI including tag."
  type        = string
}

variable "aws_region" {
  description = "AWS region for the CloudWatch log driver."
  type        = string
}

variable "desired_count" {
  description = "Desired number of Fargate task replicas."
  type        = number
}

variable "db_host" {
  description = "Database hostname. Leave empty if not yet provisioned."
  type        = string
}

variable "db_name" {
  description = "PostgreSQL database name."
  type        = string
}

variable "db_user" {
  description = "PostgreSQL username."
  type        = string
}

variable "db_password_secret_arn" {
  description = "Secrets Manager ARN for the DB password. Leave empty to skip."
  type        = string
}

variable "log_retention_days" {
  description = "Days to retain ECS container logs in CloudWatch."
  type        = number
}

variable "common_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
