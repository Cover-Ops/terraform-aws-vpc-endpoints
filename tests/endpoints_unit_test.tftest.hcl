# Offline check of the service names the kit builds and the route tables it attaches them to:
# terraform test. Plan only, with a mocked provider, so it needs no AWS account.
# Needs Terraform 1.7+ for mock_provider; the module itself still works on 1.6.

mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      region = "ap-south-1"
    }
  }
}

variables {
  project         = "acme"
  environment     = "production"
  owner           = "platform@acme.example"
  vpc_id          = "vpc-0a1b2c3d4e5f67890"
  route_table_ids = ["rtb-0a1b2c3d4e5f67890", "rtb-09876543210fedcba"]
}

run "both_gateway_endpoints_in_the_applied_region" {
  command = plan

  assert {
    condition     = aws_vpc_endpoint.gateway["s3"].service_name == "com.amazonaws.ap-south-1.s3"
    error_message = "The S3 endpoint must name the region the kit is applied in."
  }

  assert {
    condition     = aws_vpc_endpoint.gateway["dynamodb"].service_name == "com.amazonaws.ap-south-1.dynamodb"
    error_message = "The DynamoDB endpoint must name the region the kit is applied in."
  }

  assert {
    condition     = alltrue([for e in aws_vpc_endpoint.gateway : e.vpc_endpoint_type == "Gateway"])
    error_message = "Gateway endpoints are the free kind; an Interface endpoint bills per hour."
  }

  assert {
    condition     = alltrue([for e in aws_vpc_endpoint.gateway : e.route_table_ids == toset(var.route_table_ids)])
    error_message = "Every route table given must get a route, or its subnets keep paying the NAT gateway."
  }

  assert {
    condition     = aws_vpc_endpoint.gateway["s3"].tags.Name == "acme-production-s3"
    error_message = "Each endpoint must be named for its project, environment and service."
  }
}

run "one_service_on_its_own" {
  command = plan

  variables {
    services = ["s3"]
  }

  assert {
    condition     = keys(aws_vpc_endpoint.gateway) == ["s3"]
    error_message = "Asking for S3 alone must not create a DynamoDB endpoint."
  }
}

run "a_subnet_id_is_not_a_route_table" {
  command = plan

  variables {
    route_table_ids = ["subnet-0a1b2c3d4e5f67890"]
  }

  expect_failures = [var.route_table_ids]
}
