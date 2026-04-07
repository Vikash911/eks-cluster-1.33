output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = aws_eks_cluster.techvk-eks.endpoint
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = aws_security_group.eks_cluster_sg.id
}

output "cluster_name" {
  description = "The name of the EKS cluster"
  value       = aws_eks_cluster.techvk-eks.name
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = aws_eks_cluster.techvk-eks.certificate_authority[0].data
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC Provider"
  value       = aws_iam_openid_connect_provider.eks_oidc.arn
}

output "oidc_provider_url" {
  description = "URL of the OIDC Provider"
  value       = aws_iam_openid_connect_provider.eks_oidc.url
}


output "eks_ec2_private_ip" {
  description = "Private IP of the EKS EC2 instance"
  value       = aws_instance.eks_ec2.private_ip
}

output "eks_ec2_key_name" {
  description = "Name of the SSH key pair for EKS EC2 instance"
  value       = aws_key_pair.eks_key.key_name
}
