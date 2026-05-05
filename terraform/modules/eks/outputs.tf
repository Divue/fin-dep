output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_ca_data" {
  description = "Base64-encoded cluster CA certificate."
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "node_group_id" {
  description = "Managed node group resource ID."
  value       = aws_eks_node_group.main.id
}

output "node_asg_name" {
  description = "Auto Scaling group name for the node group."
  value       = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
}

output "cluster_log_group_name" {
  description = "CloudWatch log group for EKS control-plane logs."
  value       = aws_cloudwatch_log_group.cluster.name
}
