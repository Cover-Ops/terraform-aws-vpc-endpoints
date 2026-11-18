# Changelog

Semantic versions. Every release lists its sandbox test result.

## 0.1.0 (2026-11-18)
- First release: Free gateway endpoints so traffic from private subnets to S3 and DynamoDB stops going through the NAT gateway, which bills every gigabyte.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
