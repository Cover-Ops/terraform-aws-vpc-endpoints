# NAT saver: S3 and DynamoDB gateway endpoints

A CoverOps Marketplace kit. A NAT gateway bills every gigabyte that passes through it, and traffic to S3 and DynamoDB is often most of it: container image layers, backups, logs. Gateway endpoints for those two services are free and take that traffic off the NAT gateway with a route-table change. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-11-18**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| Gateway VPC endpoint for S3 | S3 traffic from the route tables you name bypasses the NAT gateway | Free |
| Gateway VPC endpoint for DynamoDB | The same for DynamoDB | Free |

**Estimated monthly cost: ₹0** (estimate, at AWS list prices). Gateway endpoints are free. The saving is the NAT gateway's data processing charge (US$0.045 per GB list price in Mumbai) on that traffic.

## Mandatory tags
The kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`. Put the same tags in your provider's `default_tags` (see the example) so everything you create carries them. The CoverOps Platform reads these tags to say who owns each rupee.

## Before you apply
- `route_table_ids` takes **route table ids** (`rtb-...`), not subnet ids. Look them up under VPC → Route tables, or `aws ec2 describe-route-tables`; the plan refuses anything else.
- Name the route tables of the subnets that actually talk to S3 or DynamoDB, usually the private ones behind the NAT gateway. A route table the endpoint is not in keeps paying for the NAT gateway.
- A route table may hold only so many prefix-list routes; a table already full of them rejects the endpoint.
- Nothing is removed: the NAT gateway and its routes stay as they are. Only S3 and DynamoDB traffic moves.

## Use

```hcl
module "endpoints" {
  source = "github.com/Cover-Ops/terraform-aws-vpc-endpoints?ref=v0.1.0"

  project         = "acme"
  environment     = "production"
  owner           = "platform@acme.example"
  vpc_id          = "vpc-..."
  route_table_ids = ["rtb-..."] # the private subnets' route tables
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `vpc_id` | The VPC whose private subnets reach S3 or DynamoDB through a NAT gateway today. | required |
| `route_table_ids` | Route tables of the subnets that should use the endpoints (usually the private ones behind the NAT gateway). Subnet ids do not work here. | required |
| `services` | Gateway endpoints to add. S3 and DynamoDB are the only gateway endpoints AWS offers, and both are free. | `["s3", "dynamodb"]` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs
`tags`, `endpoint_ids`.

## Before you destroy
Destroy removes the endpoints and their routes, so S3 and DynamoDB traffic goes back through the NAT gateway and the charge comes back. **If those subnets have no NAT gateway or internet route, destroying the endpoint cuts their access to S3 and DynamoDB altogether.** Nothing in S3 or DynamoDB is touched.

## Good to know
- Gateway endpoints reach S3 buckets and DynamoDB tables **in the same region** only. Cross-region traffic still goes through the NAT gateway.
- Adding the endpoint changes routes right away. Existing connections keep working; new ones use the endpoint.
- A bucket policy that allows only certain IP addresses will refuse traffic through the endpoint (it arrives with a private address). Allow `aws:SourceVpce` as well.
- Interface endpoints (for ECR, CloudWatch and others) are not free and are not in this kit.
- `terraform test` checks the service names, the route tables and the input checks offline, with a mocked provider and no AWS account.

## Support
Open an issue on GitHub. Want CoverOps engineers to apply it for you? See the setup service on marketplace.coverops.dev.

## Trademarks
Not affiliated with, endorsed by or sponsored by the owners of AWS, Terraform, OpenTofu and GitHub. These names are used only to describe what the kit works with; any trademarks belong to their owners.
