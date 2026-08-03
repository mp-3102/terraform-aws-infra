variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used for naming/tagging all resources"
  type        = string
  default     = "tf-aws-infra-dev"
}

variable "instance_type" {
  description = "EC2 instance type — t3.micro or t2.micro are free-tier eligible"
  type        = string
  default     = "t3.micro"
}

variable "my_ip" {
  description = "Your public IP in CIDR form, e.g. 1.2.3.4/32 — restricts SSH access"
  type        = string
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH (create in AWS console under EC2 > Key Pairs first). Leave null to skip SSH access entirely."
  type        = string
  default     = null
}
