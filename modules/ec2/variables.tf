variable "project_name" {
  description = "Prefix used for naming/tagging all resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type — t3.micro or t2.micro are free-tier eligible"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "VPC ID to launch the security group in"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in"
  type        = string
}

variable "my_ip" {
  description = "Your public IP in CIDR form, e.g. 1.2.3.4/32 — used to restrict SSH"
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile name to attach to the instance"
  type        = string
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH access (create one in the AWS console first, or set to null to skip SSH access)"
  type        = string
  default     = null
}
