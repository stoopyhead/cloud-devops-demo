variable "project" {
  description = "Name prefix for all resources"
  type        = string
  default     = "cloud-devops-demo"
}

variable "region" {
  description = "AWS region (Ireland by default)"
  type        = string
  default     = "eu-west-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.31"
}

variable "node_instance_type" {
  description = "Worker node size (t3.small keeps cost low)"
  type        = string
  default     = "t3.small"
}

variable "node_desired_size" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "github_repo" {
  description = "GitHub repo allowed to deploy via OIDC, e.g. stoopyhead/cloud-devops-demo"
  type        = string
}
