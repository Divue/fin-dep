output "namespace" {
  description = "Kubernetes namespace where ArgoCD is installed."
  value       = kubernetes_namespace.argocd.metadata[0].name
}

output "application_name" {
  description = "ArgoCD Application name for the web-app."
  value       = "web-app"
}
