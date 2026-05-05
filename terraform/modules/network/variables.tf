variable "name" {
  description = "Prefix for all network resource names."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "azs" {
  description = "List of two Availability Zone names."
  type        = list(string)
}

variable "common_tags" {
  description = "Tags applied to every resource."
  type        = map(string)
}
