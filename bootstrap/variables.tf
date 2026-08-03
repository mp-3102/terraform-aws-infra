variable "aws_region" {
  description = "AWS region to create the state backend in"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name used as a prefix for all bootstrap resources"
  type        = string
  default     = "tf-aws-infra"
}
