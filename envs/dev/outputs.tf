output "instance_public_ip" {
  description = "Visit http://<this-ip> to see the Terraform-deployed page"
  value       = module.ec2.public_ip
}

output "s3_bucket_name" {
  value = module.s3.bucket_name
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
