variable "project_name" {
  description = "Prefix used for naming/tagging all resources"
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket the EC2 role is allowed to read from"
  type        = string
}
