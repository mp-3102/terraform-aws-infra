module "vpc" {
  source       = "../../modules/vpc"
  project_name = var.project_name
}

module "s3" {
  source       = "../../modules/s3"
  project_name = var.project_name
}

module "iam" {
  source       = "../../modules/iam"
  project_name = var.project_name
  bucket_arn   = module.s3.bucket_arn
}

module "ec2" {
  source                 = "../../modules/ec2"
  project_name            = var.project_name
  instance_type           = var.instance_type
  vpc_id                  = module.vpc.vpc_id
  subnet_id               = module.vpc.public_subnet_ids[0]
  my_ip                   = var.my_ip
  instance_profile_name   = module.iam.instance_profile_name
  key_name                = var.key_name
}
