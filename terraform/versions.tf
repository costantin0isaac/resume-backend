terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }

  backend "s3" {
    bucket       = "cv-tfstate-293532442638"
    key          = "backend/terraform.tfstate"
    region       = "eu-south-2"
    use_lockfile = true
  }
}

provider "aws" {
  region = "eu-south-2"
}
