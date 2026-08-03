# AWS Infrastructure as Code — Terraform

Modular Terraform project that provisions a small but "real" AWS environment:
a VPC with public subnets across two AZs, an EC2 instance with a scoped IAM
role, and an S3 bucket — all using a remote state backend (S3 + DynamoDB
locking) and reusable modules instead of one flat file.

This was built to replace manual AWS Console clicking with reviewable,
version-controlled infrastructure.

## Architecture

```
                         ┌─────────────────────────────────────┐
                         │              AWS Account              │
                         │                                       │
                         │   VPC (10.0.0.0/16)                   │
                         │   ┌───────────────┐ ┌───────────────┐ │
                         │   │ Public Subnet │ │ Public Subnet │ │
                         │   │   AZ-a        │ │   AZ-b        │ │
                         │   │  ┌─────────┐  │ │               │ │
                         │   │  │  EC2    │  │ │               │ │
                         │   │  │ t3.micro│  │ │               │ │
                         │   │  └────┬────┘  │ │               │ │
                         │   └───────┼───────┘ └───────────────┘ │
                         │           │ IAM instance profile       │
                         │           ▼ (read-only, scoped to      │
                         │      ┌─────────┐     this bucket only) │
                         │      │   S3    │◄────────────────────  │
                         │      │ bucket  │                       │
                         │      └─────────┘                       │
                         └─────────────────────────────────────┘

     Remote state: S3 bucket + DynamoDB lock table (created by /bootstrap)
```

## Repo layout

```
terraform-aws-infra/
├── bootstrap/          # One-time: creates the S3 bucket + DynamoDB table
│                       # that hold Terraform's remote state (uses local
│                       # state itself — chicken-and-egg problem, this is
│                       # the standard way to solve it)
├── modules/
│   ├── vpc/            # VPC, public subnets, IGW, route table
│   ├── ec2/            # EC2 instance, security group, key pair
│   ├── iam/            # IAM role + instance profile, least-privilege policy
│   └── s3/             # S3 bucket, versioning, public-access block
└── envs/
    └── dev/            # Wires the modules together for the "dev" environment
```

Why modules + envs/dev instead of one flat file: it mirrors how this is
structured on real teams, and it means adding a "prod" environment later is
just a new folder that reuses the same modules with different variables.

## Design decisions (worth mentioning in an interview)

- **No NAT Gateway.** NAT Gateways aren't free-tier eligible (~$0.045/hr +
  data processing charges). Instances that need outbound internet use a
  public subnet + public IP instead. This is a documented trade-off for a
  free-tier demo project, not something I'd do for a production workload
  handling sensitive data.
- **IAM least privilege.** The EC2 instance role is scoped to
  `s3:GetObject`/`s3:ListBucket` on the one bucket this project creates —
  not a wildcard `AmazonS3FullAccess`.
- **Remote state + locking.** State lives in S3 (versioned) with a DynamoDB
  table for locking, so two people (or two terminal tabs) can't corrupt state
  by applying at the same time.
- **SSH locked to one IP.** The security group only opens port 22 to a
  `my_ip` variable, not `0.0.0.0/0`.

## Prerequisites

- An AWS account (free tier)
- Terraform >= 1.6
- AWS CLI, configured with an IAM user that has programmatic access
- See `SETUP.md` for exact install on Windows, macOS, or Linux

## How to run it

```bash
# 1. One-time: create the remote state backend
cd bootstrap
terraform init
terraform apply

# note the bucket name and dynamodb table name from the output,
# then paste them into envs/dev/backend.tf

# 2. Deploy the actual infrastructure
cd ../envs/dev
terraform init
terraform plan
terraform apply
```

To tear everything down and avoid any charges:

```bash
cd envs/dev
terraform destroy
cd ../../bootstrap
terraform destroy
```

## What this demonstrates

- Codifying infra that's normally clicked together in the AWS Console
- Terraform module design (composition over copy-paste)
- Remote state + state locking, the thing most Terraform tutorials skip
- Least-privilege IAM instead of broad managed policies
- Cost-aware architecture decisions on a free-tier constraint
