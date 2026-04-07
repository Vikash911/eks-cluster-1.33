output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "List of database subnet IDs"
  value       = aws_subnet.database[*].id
}

output "node_subnet_ids" {
  description = "List of node subnet IDs"
  value       = aws_subnet.node[*].id
}

output "node_subnet_id_1a" {
  description = "Node subnet ID in ap-south-1a"
  value       = aws_subnet.node[0].id
}

output "node_subnet_id_1b" {
  description = "Node subnet ID in ap-south-1b"
  value       = aws_subnet.node[1].id
}

output "node_subnet_id_1c" {
  description = "Node subnet ID in ap-south-1c"
  value       = aws_subnet.node[2].id
}

output "vpc_cidr" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
} 