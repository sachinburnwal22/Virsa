variable "aws_region" {
  description = "AWS region to deploy Virasa infrastructure into"
  type        = string
  default     = "ap-southeast-2"
}

variable "project_name" {
  description = "Project identifier used for resource naming and tags"
  type        = string
  default     = "virasa"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the Virasa VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "my_ip_cidr" {
  description = "Your public IPv4 CIDR allowed for SSH and Nagios Web UI access (e.g., 203.0.113.10/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0)) && var.my_ip_cidr != "0.0.0.0/0"
    error_message = "my_ip_cidr must be a valid IPv4 CIDR and must not be 0.0.0.0/0."
  }
}

variable "ssh_public_key_path" {
  description = "Path to the local SSH public key file used to create the AWS key pair"
  type        = string
}

variable "app_instance_type" {
  description = "EC2 instance type for the Virasa application server"
  type        = string
  default     = "t3.micro"
}

variable "monitoring_instance_type" {
  description = "EC2 instance type for the Nagios monitoring server"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size in GB for each EC2 instance"
  type        = number
  default     = 20
}
