output "vpc_id" {
  description = "Identifier of the custom VPC."
  value       = aws_vpc.main.id
}

output "subnet_ids" {
  description = "Subnet identifiers keyed by logical name."
  value = {
    for key, subnet in aws_subnet.subnets : key => subnet.id
  }
}

output "instance_private_ips" {
  description = "Private IP addresses for each server."
  value = {
    for key, instance in aws_instance.servers : key => instance.private_ip
  }
}

output "server_a_public_ip" {
  description = "Public IP for server A to support SSH access."
  value       = aws_instance.servers["server_a"].public_ip
}
