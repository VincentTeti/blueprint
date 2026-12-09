output "vpc_id" {
  description = "ID of the Citadel VPC."
  value       = aws_vpc.main.id
}

output "web_server_ids" {
  description = "Instance IDs of the web servers, by availability zone letter."
  value       = { for k, i in aws_instance.web : k => i.id }
}

output "alb_dns_name" {
  description = "Open this address in a browser once the stack is applied."
  value       = var.enable_alb ? aws_lb.web[0].dns_name : null
}
