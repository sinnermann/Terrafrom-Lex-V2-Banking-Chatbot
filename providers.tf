# Configures Terraform CLI version and downloads the AWS and Archive providers.
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    # AWS provider v5.70+: includes full support for Amazon Lex V2 (aws_lexv2models_*).
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    # Archive provider: automatically packages lambda/banking_bot.py into a .zip archive.
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.6"
    }
  }
}

# Sets the AWS Region and applies uniform tags to every provisioned resource.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "Lab"
      ManagedBy   = "Terraform"
    }
  }
}
