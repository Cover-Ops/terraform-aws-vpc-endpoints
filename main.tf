# CoverOps Marketplace kit: VPC gateway endpoints (the NAT saver).
# S3 and DynamoDB traffic from private subnets goes through free gateway endpoints instead of the
# NAT gateway, which bills every gigabyte it carries. Apache 2.0.

data "aws_region" "this" {}

locals {
  tags = merge(var.extra_tags, {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    CostCentre  = var.cost_centre
    ManagedBy   = "terraform"
    Kit         = "coverops/aws-vpc-endpoints"
  })
}

resource "aws_vpc_endpoint" "gateway" {
  for_each          = toset(var.services)
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.this.region}.${each.value}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.route_table_ids
  tags              = merge(local.tags, { Name = "${var.project}-${var.environment}-${each.value}" })
}
