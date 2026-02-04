terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -------------------------------
# SSH KEY GENERATION
# -------------------------------
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "this" {
  key_name   = "strapi-key-v2"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

resource "local_file" "pem_file" {
  filename        = "strapi-key.pem"
  content         = tls_private_key.ssh_key.private_key_pem
  file_permission = "0400"
}

# -------------------------------
# EC2 MODULE
# -------------------------------
module "ec2" {
  source = "./modules/ec2"

  ami_id        = var.ami_id
  instance_type = var.instance_type
  key_name      = aws_key_pair.this.key_name
  user_data     = file("${path.module}/scripts/setup_strapi.sh")

  tags = {
    Name = "strapi-ec2"
  }

  depends_on = [
    aws_key_pair.this
  ]
}
