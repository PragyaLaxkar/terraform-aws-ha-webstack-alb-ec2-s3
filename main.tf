resource "aws_vpc" "demo-vpc" {
  cidr_block = var.vpc_cidr
}

resource "aws_subnet" "sub1" {
  vpc_id                  = aws_vpc.demo-vpc.id
  cidr_block              = var.public_subnet_cidrs[0]
  availability_zone       = var.public_subnet_azs[0]
  map_public_ip_on_launch = true
}

resource "aws_subnet" "sub2" {
  vpc_id                  = aws_vpc.demo-vpc.id
  cidr_block              = var.public_subnet_cidrs[1]
  availability_zone       = var.public_subnet_azs[1]
  map_public_ip_on_launch = true
}

resource "aws_internet_gateway" "demo-igw" {
  vpc_id = aws_vpc.demo-vpc.id
}

resource "aws_route_table" "demo-rt" {
  vpc_id = aws_vpc.demo-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo-igw.id
  }
}

resource "aws_route_table_association" "demo-rta1" {
  subnet_id      = aws_subnet.sub1.id
  route_table_id = aws_route_table.demo-rt.id
}

resource "aws_route_table_association" "demo-rta2" {
  subnet_id      = aws_subnet.sub2.id
  route_table_id = aws_route_table.demo-rt.id
}

resource "aws_security_group" "demo-sg" {
  name   = "${var.project_name}-web"
  vpc_id = aws_vpc.demo-vpc.id
  ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "SSH from VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_ingress_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

resource "aws_s3_bucket" "demo-bucket" {
  bucket = var.s3_bucket_name
}

resource "aws_s3_object" "site_images" {
  for_each = fileset("${path.module}/site/images", "*.png")

  bucket = aws_s3_bucket.demo-bucket.id
  key    = "site/images/${each.value}"
  source = "${path.module}/site/images/${each.value}"

  etag = filemd5("${path.module}/site/images/${each.value}")
}

resource "aws_iam_role" "ec2_s3_role" {
  name = "${var.project_name}-ec2-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "ec2_s3_policy" {
  name = "${var.project_name}-ec2-s3-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.demo-bucket.arn
        ]
      },
      {
        Sid    = "ReadOnlyObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = [
          "${aws_s3_bucket.demo-bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_s3_attach" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = aws_iam_policy.ec2_s3_policy.arn
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-instance-profile"
  role = aws_iam_role.ec2_s3_role.name
}

resource "aws_instance" "web-server1" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.demo-sg.id]
  subnet_id              = aws_subnet.sub1.id
  user_data              = templatefile("${path.module}/userdata.sh", { aws_region = var.aws_region, bucket_name = var.s3_bucket_name })
  user_data_replace_on_change = true
  iam_instance_profile    = aws_iam_instance_profile.ec2_profile.name

  depends_on = [aws_s3_object.site_images]
}

resource "aws_instance" "web-server2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.demo-sg.id]
  subnet_id              = aws_subnet.sub2.id
  user_data              = templatefile("${path.module}/userdata1.sh", { aws_region = var.aws_region, bucket_name = var.s3_bucket_name })
  user_data_replace_on_change = true
  iam_instance_profile    = aws_iam_instance_profile.ec2_profile.name

  depends_on = [aws_s3_object.site_images]
}

# Create ALB
resource "aws_lb" "demo-alb" {
  name               = var.alb_name
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.demo-sg.id]
  subnets         = [aws_subnet.sub1.id, aws_subnet.sub2.id]

  tags = {
    Name = "${var.project_name}-alb"
  }
}

resource "aws_lb_target_group" "demo-tg" {
  name     = var.target_group_name
  port     = 80
  protocol = "HTTP"

  vpc_id   = aws_vpc.demo-vpc.id

  health_check {
    path = "/"
    port = "traffic-port"
  }
}

resource "aws_lb_target_group_attachment" "attach1" {
  target_group_arn = aws_lb_target_group.demo-tg.arn
  target_id        = aws_instance.web-server1.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "attach2" {
  target_group_arn = aws_lb_target_group.demo-tg.arn
  target_id        = aws_instance.web-server2.id
  port             = 80
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.demo-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    target_group_arn = aws_lb_target_group.demo-tg.arn
    type             = "forward"
  }
}

output "load_balancer_dns" {
  value = aws_lb.demo-alb.dns_name
}