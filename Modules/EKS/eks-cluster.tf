resource "aws_iam_policy" "eks_describe_policy" {
  name = "${var.org_name}-${var.env}-eks-describe-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster"
        ]
        Resource = "arn:aws:eks:ap-south-1:029216383360:cluster/${var.org_name}-${var.env}-eks"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_eks_describe" {
  role       = aws_iam_role.eks_ec2_role.name
  policy_arn = aws_iam_policy.eks_describe_policy.arn
}

resource "aws_iam_role" "techvk-eks-role" {
  name = "${var.org_name}-${var.env}-eks-role"

  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "eks.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "techvk-eks-AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = "${aws_iam_role.techvk-eks-role.name}"
}

resource "aws_iam_role_policy_attachment" "techvk-eks-AmazonEKSServicePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
  role       = "${aws_iam_role.techvk-eks-role.name}"
}


resource "aws_eks_cluster" "techvk-eks" {
  name          = "${var.org_name}-${var.env}-eks"
  role_arn      = "${aws_iam_role.techvk-eks-role.arn}"
  version       = var.cluster_version

   # Add this block to enable Access Entry API support
  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    subnet_ids              = "${var.cluster_subnets}"
    endpoint_private_access = true
    endpoint_public_access  = false
    security_group_ids      = [aws_security_group.eks_cluster_sg.id]
  }


  depends_on = [
    aws_iam_role_policy_attachment.techvk-eks-AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.techvk-eks-AmazonEKSServicePolicy,
  ]
  
  tags = merge(
    local.common_tags,
    tomap(
      { 
        "Name" = "${var.org_name}-${var.env}-eks-cluster" 
        "alpha.eksctl.io/cluster-oidc-enabled" = "true"
      }
    )
  )
}

resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.org_name}-${var.env}-eks-cluster-sg"
  description = "${var.org_name}-${var.env}-eks-cluster-sg"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow all internal traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    { 
      "Name" = "${var.org_name}-${var.env}-eks-cluster-sg"
    }
  )
}

# Create OIDC Provider for IRSA
data "tls_certificate" "eks" {
  url = aws_eks_cluster.techvk-eks.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks_oidc" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.techvk-eks.identity[0].oidc[0].issuer

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-oidc"
    }
  )
}



# Create SSH key pair for EC2 instance
resource "tls_private_key" "eks_rsa" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "eks_key" {
  key_name   = "${var.org_name}-${var.env}-eks-key"
  public_key = tls_private_key.eks_rsa.public_key_openssh

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-key"
    }
  )
}

resource "local_file" "eks_key_priv" {
  content  = tls_private_key.eks_rsa.private_key_pem
  filename = "${var.org_name}-${var.env}-eks-key.pem"
}

# IAM role for EC2 instance
resource "aws_iam_role" "eks_ec2_role" {
  name = "${var.org_name}-${var.env}-eks-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-ec2-role"
    }
  )
}

# Attach SSM policy to EC2 role
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.eks_ec2_role.name
}

# Attach CloudWatch policy to EC2 role
resource "aws_iam_role_policy_attachment" "cloudwatch_policy" {
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentAdminPolicy"
  role       = aws_iam_role.eks_ec2_role.name
}

# Create instance profile
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.org_name}-${var.env}-eks-ec2-instance-profile"
  role = aws_iam_role.eks_ec2_role.name

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-ec2-instance-profile"
    }
  )
}

# Security group for EC2 instance
resource "aws_security_group" "eks_ec2_sg" {
  name        = "${var.org_name}-${var.env}-eks-ec2-sg"
  description = "Security group for EKS EC2 instance"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-ec2-sg"
    }
  )
}

# IAM Role for EBS CSI Driver with IRSA (IAM Roles for Service Accounts)
resource "aws_iam_role" "ebs_csi_driver_role" {
  name = "${var.org_name}-${var.env}-ebs-csi-driver-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.eks_oidc.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${aws_iam_openid_connect_provider.eks_oidc.url}:sub" = "system:serviceaccount:kube-system:ebs-csi-controller-sa"
          }
        }
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-ebs-csi-driver-role"
    }
  )
}

# Attach the AmazonEBSCSIDriverPolicy to the EBS CSI Driver Role
resource "aws_iam_role_policy_attachment" "ebs_csi_driver_policy" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  role       = aws_iam_role.ebs_csi_driver_role.name
}
/*
resource "aws_iam_role_policy_attachment" "eks_admin" {
  role       = aws_iam_role.eks_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
resource "aws_eks_access_policy_association" "ec2_admin" {
  cluster_name  = aws_eks_cluster.techvk-eks.name
  principal_arn = aws_iam_role.eks_ec2_role.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
*/

# EBS CSI Driver Add-on for EKS
resource "aws_eks_addon" "ebs_csi_driver" {
  cluster_name                = aws_eks_cluster.techvk-eks.name
  addon_name                  = "aws-ebs-csi-driver"
  addon_version               = var.ebs_csi_driver_version # Specify the desired version, e.g., "v1.23.0-eksbuild.1"
  service_account_role_arn    = aws_iam_role.ebs_csi_driver_role.arn

  depends_on = [
    aws_eks_cluster.techvk-eks,
    aws_iam_role_policy_attachment.ebs_csi_driver_policy,
    aws_eks_node_group.system_nodes
  ]

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-ebs-csi-driver"
    }
  )
}

# EC2 instance for EKS access
resource "aws_instance" "eks_ec2" {
  ami                         = var.ami_ubuntu22
  instance_type              = var.instance_type_eks_ec2
  subnet_id                  = var.node_subnet_1
  availability_zone          = var.az[0]
  key_name                   = aws_key_pair.eks_key.key_name
  associate_public_ip_address = false
  vpc_security_group_ids     = [aws_security_group.eks_ec2_sg.id]
  disable_api_termination    = true
  disable_api_stop          = false
  iam_instance_profile       = aws_iam_instance_profile.ec2_instance_profile.name

  root_block_device {
    volume_type           = "gp3"
    volume_size          = var.volume_size_eks_ec2
    delete_on_termination = true
  }

 user_data = <<-EOF
#!/bin/bash
set -e

# Update system
apt-get update -y

# Install required packages
apt-get install -y apt-transport-https ca-certificates curl unzip

# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
mv kubectl /usr/local/bin/

# Install AWS CLI v2
cd /tmp
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip -o awscliv2.zip
./aws/install

# Verify installations
aws --version
kubectl version --client

EOF

  tags = merge(
    local.common_tags,
    {
      Name = "${var.org_name}-${var.env}-eks-ec2"
    }
  )

  lifecycle {
    ignore_changes = [
      user_data
    ]
  }

  depends_on = [
    aws_key_pair.eks_key,
    aws_iam_instance_profile.ec2_instance_profile
  ]
}
