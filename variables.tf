variable "region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_prefix" {
  description = "Prefix used for naming resources."
  type        = string
  default     = "network-lab"
}

variable "vpc_cidr" {
  description = "CIDR block for the custom VPC."
  type        = string
  default     = "10.0.0.0/16" // Allow All
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to reach server A via SSH."
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = length(var.allowed_ssh_cidrs) > 0
    error_message = "Provide at least one CIDR block that can reach server A."
  }
}

variable "instance_type" {
  description = "Instance type used for all EC2 servers."
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair for SSH access to server A."
  type        = string
  default     = "my-aws-key"
}

variable "default_tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    Environment = "Development"
    Owner       = "ZhouYe"
  }
}
