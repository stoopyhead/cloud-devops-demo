terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Optional: store state remotely once you have an S3 bucket.
  # backend "s3" {
  #   bucket = "your-tfstate-bucket"
  #   key    = "cloud-devops-demo/terraform.tfstate"
  #   region = "eu-west-1"
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
    }
  }
}
