output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "endpoint_ids" {
  description = "Gateway endpoint id per service."
  value       = { for k, e in aws_vpc_endpoint.gateway : k => e.id }
}
