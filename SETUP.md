# Setup Guide (Windows / macOS / Linux)

Step-by-step for getting this running from a clean machine, whichever OS
you're on. Jump to your section:

- [Windows](#windows)
- [macOS](#macos)
- [Linux](#linux)

---

## Windows

### 1. Install Terraform

Easiest way — using [Chocolatey](https://chocolatey.org/install) (a package
manager for Windows). Open **PowerShell as Administrator** and run:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

Then close and reopen PowerShell (no longer needs admin), and run:

```powershell
choco install terraform -y
```

Verify:

```powershell
terraform -version
```

If you'd rather not use Chocolatey: download the Windows zip from
https://developer.hashicorp.com/terraform/install, extract `terraform.exe`
into a folder like `C:\terraform`, then add that folder to your PATH
(Settings → System → About → Advanced system settings → Environment
Variables → edit `Path` → add `C:\terraform`).

### 2. Install AWS CLI

```powershell
choco install awscli -y
```

or download the MSI installer directly from
https://awscli.amazonaws.com/AWSCLIV2.msi and run it.

Verify:

```powershell
aws --version
```

### 3. Create an IAM user for Terraform (don't use your root account)

1. AWS Console → IAM → Users → Create user
2. Name it something like `terraform-cli`
3. Attach policies: for this project, `AmazonEC2FullAccess`,
   `AmazonS3FullAccess`, `AmazonVPCFullAccess`, `IAMFullAccess`,
   `AmazonDynamoDBFullAccess` (broad on purpose for a learning project —
   in a real job you'd scope this down)
4. Create an **access key** (Command Line Interface use case) and download
   the CSV — you only see the secret key once

### 4. Configure AWS CLI with those credentials

```powershell
aws configure
```

It'll ask for:
- AWS Access Key ID → paste it
- AWS Secret Access Key → paste it
- Default region → `us-east-1` (or whichever region you want)
- Default output format → `json`

Test it worked:

```powershell
aws sts get-caller-identity
```

You should see your account ID and the `terraform-cli` user ARN.

### 5. Clone/open this project and run it

```powershell
cd terraform-aws-infra\bootstrap
terraform init
terraform apply
```

Type `yes` when prompted. Copy the `state_bucket_name` and
`lock_table_name` values from the output — you'll paste them into
`envs\dev\backend.tf` next.

```powershell
cd ..\envs\dev
notepad backend.tf   # paste in the bucket + table names from above
notepad terraform.tfvars   # set your_ip and any other values
terraform init
terraform plan
terraform apply
```

### 6. Find your public IP (for the `my_ip` variable)

```powershell
(Invoke-WebRequest -uri "https://api.ipify.org").Content
```

Put that in `terraform.tfvars` as `my_ip = "YOUR_IP/32"`.

### Common Windows gotchas

- If `terraform` isn't recognized after install, close and reopen your
  terminal (PATH changes need a fresh shell).
- If PowerShell blocks scripts, that's what the `Set-ExecutionPolicy` line
  above fixes — it's just for that one install command.
- Run PowerShell as Administrator only for the Chocolatey install step;
  everything else (terraform, aws, git commands) should run as a normal user.

---

## macOS

### 1. Install Terraform, AWS CLI, and Git via Homebrew

If you don't have [Homebrew](https://brew.sh) yet:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then:

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
brew install awscli
```

Verify:

```bash
terraform -version
aws --version
git --version
```

### 2. Create an IAM user for Terraform (don't use your root account)

1. AWS Console → IAM → Users → Create user
2. Name it something like `terraform-cli`
3. Attach policies: for this project, `AmazonEC2FullAccess`,
   `AmazonS3FullAccess`, `AmazonVPCFullAccess`, `IAMFullAccess`,
   `AmazonDynamoDBFullAccess` (broad on purpose for a learning project —
   in a real job you'd scope this down)
4. Create an **access key** (Command Line Interface use case) and download
   the CSV — you only see the secret key once

### 3. Configure AWS CLI with those credentials

```bash
aws configure
```

It'll ask for:
- AWS Access Key ID → paste it
- AWS Secret Access Key → paste it
- Default region → `us-east-1` (or whichever region you want)
- Default output format → `json`

Test it worked:

```bash
aws sts get-caller-identity
```

### 4. Run the project

```bash
cd terraform-aws-infra/bootstrap
terraform init
terraform apply
```

Copy the `state_bucket_name` and `lock_table_name` outputs into
`envs/dev/backend.tf`, then:

```bash
cd ../envs/dev
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars   # set my_ip and any other values
terraform init
terraform plan
terraform apply
```

### 5. Find your public IP (for the `my_ip` variable)

```bash
curl -s https://api.ipify.org
```

Put that in `terraform.tfvars` as `my_ip = "YOUR_IP/32"`.

---

## Linux

Steps below are for Debian/Ubuntu (`apt`). For Fedora/RHEL swap `apt` for
`dnf`; for Arch use `pacman`.

### 1. Install Terraform

```bash
sudo apt update && sudo apt install -y gnupg software-properties-common curl
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
```

Verify:

```bash
terraform -version
```

### 2. Install AWS CLI

```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo apt install -y unzip
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

### 3. Create an IAM user for Terraform (don't use your root account)

1. AWS Console → IAM → Users → Create user
2. Name it something like `terraform-cli`
3. Attach policies: for this project, `AmazonEC2FullAccess`,
   `AmazonS3FullAccess`, `AmazonVPCFullAccess`, `IAMFullAccess`,
   `AmazonDynamoDBFullAccess` (broad on purpose for a learning project —
   in a real job you'd scope this down)
4. Create an **access key** (Command Line Interface use case) and download
   the CSV — you only see the secret key once

### 4. Configure AWS CLI with those credentials

```bash
aws configure
```

Test it worked:

```bash
aws sts get-caller-identity
```

### 5. Run the project

```bash
cd terraform-aws-infra/bootstrap
terraform init
terraform apply
```

Copy the `state_bucket_name` and `lock_table_name` outputs into
`envs/dev/backend.tf`, then:

```bash
cd ../envs/dev
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars   # set my_ip and any other values
terraform init
terraform plan
terraform apply
```

### 6. Find your public IP (for the `my_ip` variable)

```bash
curl -s https://api.ipify.org
```

Put that in `terraform.tfvars` as `my_ip = "YOUR_IP/32"`.

---
