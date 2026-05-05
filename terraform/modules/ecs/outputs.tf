output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.main.name
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.app.name
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.ecs.dns_name
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch metric dimensions."
  value       = aws_lb.ecs.arn_suffix
}

output "target_group_arn_suffix" {
  description = "Target group ARN suffix for CloudWatch metric dimensions."
  value       = aws_lb_target_group.ecs.arn_suffix
}

output "log_group_name" {
  description = "CloudWatch log group for ECS container logs."
  value       = aws_cloudwatch_log_group.ecs.name
}
