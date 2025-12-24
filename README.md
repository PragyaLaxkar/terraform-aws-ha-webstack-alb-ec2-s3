# Terraform AWS HA Web Stack (ALB + EC2 + Private S3)

This repository provisions a simple **high-availability web stack** on AWS using Terraform:

- VPC with 2 public subnets
- 2 EC2 instances running Apache
- Application Load Balancer (ALB) in front of the instances
- **Private S3 bucket** that stores website images
- IAM Role attached to EC2 to securely fetch content from the private S3 bucket (no access keys on the server)

## Architecture

![Architecture](Architecture.png)

## How it works

- Terraform uploads local images from `site/images/` to your S3 bucket under `site/images/`.
- Each EC2 instance boots with `userdata.sh`/`userdata1.sh`.
- User-data installs Apache + AWS CLI and runs:
  - `aws s3 sync s3://<bucket>/site/ /var/www/html/`
- Apache serves the site from `/var/www/html`, and the ALB routes traffic to both instances.

## Repository structure

- `main.tf` - AWS resources (VPC, subnets, ALB, EC2, IAM, S3, uploads)
- `providers.tf` - Terraform AWS provider
- `variables.tf` - input variables (no hardcoded values)
- `terraform.tfvars.example` - example values (copy to `terraform.tfvars`)
- `userdata.sh`, `userdata1.sh` - EC2 boot scripts
- `site/images/` - local images that are uploaded to S3

## Prerequisites

- Terraform installed
- AWS account + credentials configured (for example via `aws configure`)

## Configure

1) Copy example tfvars:

```bash
copy terraform.tfvars.example terraform.tfvars
```

2) Edit `terraform.tfvars` and set a **globally unique** bucket name:

- `s3_bucket_name = "my-unique-bucket-12345"`

(Optional but recommended)
- Restrict SSH using `ssh_ingress_cidrs = ["YOUR_PUBLIC_IP/32"]`

## Deploy

```bash
terraform init
terraform apply
```

Terraform will print an output:

- `load_balancer_dns`

Open it in the browser:

- `http://<load_balancer_dns>`

## Destroy

```bash
terraform destroy
```

## Notes (Security)

- By default, SSH is open to `0.0.0.0/0` for learning purposes.
- For real projects, set `ssh_ingress_cidrs` to your IP only.

---

## Push this project to GitHub (Windows / PowerShell)

1) Create a new repository on GitHub:
- Go to GitHub -> **New repository**
- Name suggestion: `devops-ready-terraform-aws-alb-ec2-s3`
- Keep it **Public** or **Private**
- Do **not** add a README (we already created one)

2) In your project folder, run:

```powershell
git init
git add .
git commit -m "Initial commit"
git branch -M main
```

3) Add the remote (replace with your repo URL):

```powershell
git remote add origin https://github.com/<your-username>/<your-repo>.git
git push -u origin main
```

### Important

- Do NOT commit `terraform.tfstate` or `terraform.tfvars`.
- This repo includes a `.gitignore` to prevent that.
