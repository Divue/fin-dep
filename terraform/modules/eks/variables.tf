variable "name" {
  description = "Prefix for IAM roles, log groups, and node group names."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for cluster control plane and nodes."
  type        = list(string)
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the EKS public API endpoint."
  type        = list(string)
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
}

variable "desired_nodes" {
  description = "Initial desired number of worker nodes."
  type        = number
}

variable "min_nodes" {
  description = "Minimum number of worker nodes."
  type        = number
}

variable "max_nodes" {
  description = "Maximum number of worker nodes."
  type        = number
}

variable "log_retention_days" {
  description = "Days to retain EKS control-plane logs in CloudWatch."
  type        = number
}

variable "common_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
