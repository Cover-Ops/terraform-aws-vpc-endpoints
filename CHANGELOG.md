# Changelog

Semantic versions. Every release lists its sandbox test result.

## Unreleased
- `vpc_id` and `route_table_ids` are checked for shape. Passing subnet ids where route tables belong is the easy mistake here, and AWS reports it only part way through the apply.
- README: a "Before you apply" section (route table ids, not subnet ids) and a "Before you destroy" one — destroying the endpoints sends the traffic back through the NAT gateway, and in a subnet with no NAT gateway it cuts access to S3 and DynamoDB altogether.
- `.gitignore`, which this repo alone was missing, so `.terraform/` and state files cannot be committed.
- New `terraform test` file: the service names per region, the route tables each endpoint is attached to and the input checks, in plan mode against a mocked provider.
- No change to what is created.
- Sandbox test: **not needed** (the resources are unchanged; `terraform test` passes offline).

## 0.1.0 (2026-11-18)
- First release: Free gateway endpoints so traffic from private subnets to S3 and DynamoDB stops going through the NAT gateway, which bills every gigabyte.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
