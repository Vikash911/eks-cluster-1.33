variable "org_name" {
  description = "Organization name"
  type        = string
}

variable "env" {
  description = "Environment name"
  type        = string
}

variable "creationDate" {
  description = "Creation date for resources"
  type        = string
}

variable "cluster_version" {
  description = "EKS cluster version"
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the EKS cluster will be created"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "cluster_subnets" {
  description = "List of subnet IDs for the EKS cluster"
  type        = list(string)
}

variable "node_subnet_1" {
  description = "First subnet ID for the node group"
  type        = string
}

variable "node_subnet_2" {
  description = "Second subnet ID for the node group"
  type        = string
}

variable "node_subnet_3" {
  description = "Third subnet ID for the node group"
  type        = string
}

variable "disk_size" {
  description = "Size of the root volume for nodes"
  type        = string
}

variable "node_instance_type" {
  description = "Instance type for the node group"
  type        = string
}

variable "desired_size" {
  description = "Desired number of nodes in the node group"
  type        = string
}

variable "max_size" {
  description = "Maximum number of nodes in the node group"
  type        = string
}

variable "min_size" {
  description = "Minimum number of nodes in the node group"
  type        = string
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
}

# Default values for unused variables to maintain compatibility
variable "az" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

variable "eks_launch_template_version" {
  description = "Version of the EKS launch template"
  type        = string
  default     = "1"
}

variable "kms_key_arn" {
  description = "ARN of the KMS key"
  type        = string
  default     = ""
}

variable "eks_ec2_sg_id" {
  description = "Security group ID for EKS EC2 instances"
  type        = string
  default     = ""
}

variable "pritunl_ec2_sg_id" {
  description = "Security group ID for Pritunl VPN"
  type        = string
  default     = ""
}

variable "efs_app_sg_id" {
  description = "Security group ID for EFS"
  type        = string
  default     = ""
}

variable "ami_id" {
  description = "AMI ID for EKS nodes"
  type        = string
  default     = ""
}

variable "ami_ubuntu22" {
  description = "AMI ID for Ubuntu 22.04"
  type        = string
  default     = ""
}

variable "instance_type_eks_ec2" {
  description = "Instance type for EKS EC2 instances"
  type        = string
  default     = ""
}

variable "volume_size_eks_ec2" {
  description = "Size of the root volume for EKS EC2 instance in GB"
  type        = number
  default     = 30
}

variable "ira-india_desired_size" {
  description = "Desired size for IRA India node group"
  type        = string
  default     = "0"
}

variable "ira-india_max_size" {
  description = "Maximum size for IRA India node group"
  type        = string
  default     = "0"
}

variable "ira-india_min_size" {
  description = "Minimum size for IRA India node group"
  type        = string
  default     = "0"
}

variable "ira-thai_desired_size" {
  description = "Desired size for IRA Thai node group"
  type        = string
  default     = "0"
}

variable "ira-thai_max_size" {
  description = "Maximum size for IRA Thai node group"
  type        = string
  default     = "0"
}

variable "ira-thai_min_size" {
  description = "Minimum size for IRA Thai node group"
  type        = string
  default     = "0"
}

variable "ebs_csi_driver_version" {
  description = "Version of the EBS CSI Driver add-on"
  type        = string
  default     = "v1.45.0-eksbuild.2" # Use the latest compatible version for your EKS cluster
}
