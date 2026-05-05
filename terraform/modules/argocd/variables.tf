variable "git_repo_url" {
  description = "HTTPS URL of the Git repository ArgoCD watches."
  type        = string
}

variable "app_path" {
  description = "Path within the repo where application manifests live."
  type        = string
}

variable "node_group_dependency" {
  description = "EKS node group ID used as a dependency anchor."
  type        = string
}
