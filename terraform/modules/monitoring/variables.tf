variable "name" {
  description = "Prefix for alarm and dashboard names."
  type        = string
}

variable "aws_region" {
  description = "AWS region for CloudWatch dashboard widgets."
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS cluster name (CloudWatch dimension)."
  type        = string
}

variable "ecs_service_name" {
  description = "ECS service name (CloudWatch dimension)."
  type        = string
}

variable "ecs_alb_suffix" {
  description = "ALB ARN suffix (CloudWatch dimension)."
  type        = string
}

variable "ecs_target_group_suffix" {
  description = "Target group ARN suffix (CloudWatch dimension)."
  type        = string
}

variable "ecs_log_group_name" {
  description = "ECS CloudWatch log group name."
  type        = string
}

variable "eks_node_asg_name" {
  description = "EKS node group Auto Scaling group name (CloudWatch dimension)."
  type        = string
}

variable "eks_min_nodes" {
  description = "Minimum expected in-service EKS nodes; used as alarm threshold."
  type        = number
}

variable "eks_log_group_name" {
  description = "EKS control-plane CloudWatch log group name."
  type        = string
}

variable "alarm_actions" {
  description = "SNS topic ARNs to notify on alarm state changes."
  type        = list(string)
}

variable "common_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
