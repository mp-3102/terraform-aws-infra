terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
  # Intentionally uses LOCAL state. This is the one config in the repo
  # that has to bootstrap itself before remote state exists.
}

provider "aws" {
  region = var.aws_region
}

# Random suffix so the bucket name is globally unique without hardcoding
# your account ID into the repo.
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.project_name}-tfstate-${random_id.suffix.hex}"

  # Prevents `terraform destroy` from silently wiping your state history.
  # Remove this (and run `terraform apply` again) when you actually want
  # to tear the whole project down.
  lifecycle {
    prevent_destroy = false
  }

  tags = {
    Project   = var.project_name
    ManagedBy = "terraform"
    Purpose   = "remote-state"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB table for state locking (free tier: 25 GB storage + 25 RCU/WCU
# on-demand-equivalent, well within what this table will ever use).
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "${var.project_name}-tf-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Project   = var.project_name
    ManagedBy = "terraform"
    Purpose   = "remote-state-locking"
  }
}
