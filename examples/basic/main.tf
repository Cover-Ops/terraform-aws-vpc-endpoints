# S3 and DynamoDB endpoints for a VPC's private subnets. The VPC is made here only so the example runs on
# its own: use your VPC's id and its private route tables.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-2"

  # The same mandatory tags on everything else you create with this provider.
  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block = "10.42.0.0/16"
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
}

module "endpoints" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-vpc-endpoints?ref=v0.1.0"

  project         = local.project
  environment     = local.environment
  owner           = local.owner
  vpc_id          = aws_vpc.main.id
  route_table_ids = [aws_route_table.private.id]
}
