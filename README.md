# TechVK Infrastructure Deployment Documentation

## Overview
This repository contains the Terraform infrastructure code for deploying a production-grade AWS environment for TechVK. The infrastructure includes a VPC with multiple subnets, EKS cluster, and MongoDB cluster deployment.

## Architecture
The infrastructure consists of the following components:
- VPC with multiple subnet tiers (Public, Private, Database, Node)
- EKS Cluster with managed node groups
- MongoDB Cluster
- Security Groups and Network ACLs
- IAM Roles and Policies

## Prerequisites
- AWS CLI configured with appropriate credentials
- Terraform v1.0.0 or later
- kubectl installed
- AWS IAM permissions for required services

## Security Implementation
### Network Security
- VPC with CIDR block: 10.32.0.0/16
- Network ACLs for each subnet tier
- Security Groups with least privilege access
- Private subnets for sensitive workloads
- NAT Gateway for outbound internet access

### IAM Security
- Least privilege IAM roles for EKS nodes
- Required IAM policies:
  - AmazonEKSWorkerNodePolicy
  - AmazonEKS_CNI_Policy
  - AmazonEC2ContainerRegistryReadOnly
  - AmazonSSMManagedInstanceCore

### Encryption
- EBS volumes encrypted
- TLS for all API endpoints
- Secure key management for SSH access

## Infrastructure Components

### VPC Configuration
- Public Subnets: 10.32.20.0/24, 10.32.40.0/24, 10.32.60.0/24
- Private Subnets: 10.32.10.0/24, 10.32.30.0/24, 10.32.50.0/24
- Database Subnets: 10.32.70.0/24, 10.32.80.0/24, 10.32.90.0/24
- Node Subnets: 10.32.96.0/19, 10.32.160.0/19, 10.32.224.0/19

### EKS Cluster
- Kubernetes Version: 1.30
- Node Instance Type: m6a.large
- Node Group Configuration:
  - Desired Size: 3
  - Min Size: 3
  - Max Size: 3
  - Capacity Type: SPOT
- AMI: Ubuntu 22.04 LTS (ami-0f5ee92e2d63afc18)

### MongoDB Cluster
- Instance Type: t3.medium
- Volume Size: 25GB
- Additional Volume: 100GB
- Ubuntu 22.04 AMI

## Deployment Steps

1. Initialize Terraform:
```bash
terraform init
```

2. Review the execution plan:
```bash
terraform plan
```

3. Apply the infrastructure:
```bash
terraform apply
```

4. Configure kubectl:
```bash
aws eks update-kubeconfig --name techvk-prod-eks --region ap-south-1
```

## Monitoring and Maintenance


### Security Updates
- Regular AMI updates
- Security group review
- IAM policy audit
- Network ACL review

## Compliance and Governance

### Resource Tagging
All resources are tagged with:
- Organization: techvk
- Environment: prod
- Creation Date: 2026-04-07

### Access Control
- VPN access required for management
- Security group rules for specific IP ranges
- IAM role-based access control

## Cost Management
- Spot instances for EKS nodes
- Appropriate instance sizing
- Resource tagging for cost allocation
- Regular cost optimization review


## Support and Maintenance

### Regular Maintenance Tasks
- AMI updates
- Security patches
- Performance optimization
- Cost optimization

## Contact Information
For any infrastructure-related issues or queries, please contact the DevOps team.

## License
This infrastructure code is proprietary and confidential. Unauthorized copying, distribution, or use is strictly prohibited. 
