# Fill these in with the outputs from `terraform apply` in /bootstrap.
# Terraform backend config does NOT support variables, so these values
# must be hardcoded here.
terraform {
  backend "s3" {
    bucket         = "REPLACE_WITH_state_bucket_name_OUTPUT"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1" # must match bootstrap/variables.tf aws_region
    dynamodb_table = "REPLACE_WITH_lock_table_name_OUTPUT"
    encrypt        = true
  }
}
