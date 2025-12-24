variable "project_name" {
  type        = string
  description = "Project name used for naming resources"
  default     = "terraform-aws-ha-webstack"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDR blocks"
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "public_subnet_azs" {
  type        = list(string)
  description = "Availability zones for the public subnets"
  default     = ["us-east-1a", "us-east-1b"]
}

variable "ami_id" {
  type        = string
  description = "AMI ID for EC2 instances"
  default     = "ami-0ecb62995f68bb549"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "s3_bucket_name" {
  type        = string
  description = "S3 bucket name (must be globally unique)"
}

variable "ssh_ingress_cidrs" {
  type        = list(string)
  description = "CIDR blocks allowed to SSH into the instances"
  default     = ["0.0.0.0/0"]
}

variable "alb_name" {
  type        = string
  description = "Application Load Balancer name"
  default     = "demo-alb"
}

variable "target_group_name" {
  type        = string
  description = "Target group name"
  default     = "demo-tg"
}