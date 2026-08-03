output "state_bucket_name" {
  description = "Paste this into envs/dev/backend.tf as the 'bucket' value"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "lock_table_name" {
  description = "Paste this into envs/dev/backend.tf as the 'dynamodb_table' value"
  value       = aws_dynamodb_table.terraform_locks.name
}

output "aws_region" {
  description = "Region the backend lives in — must match envs/dev/backend.tf"
  value       = var.aws_region
}
