resource "aws_security_group" "eks_sg" {
  name        = "${var.org_name}-${var.env}-eks-security-group"
  vpc_id      = var.vpc_id 

  ingress {
    from_port   = 0
    to_port     = 65535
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
    { "Name" = "${var.org_name}-${var.env}-eks-security-group" }
  )
}

resource "aws_iam_role" "techvk" {
  name = "${var.org_name}-${var.env}-cluster-role"

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}

resource "aws_iam_role_policy_attachment" "techvk-AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.techvk.name
}

resource "aws_iam_role_policy_attachment" "techvk-AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.techvk.name
}

resource "aws_iam_role_policy_attachment" "techvk-AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.techvk.name
}

resource "aws_iam_role_policy_attachment" "techvk-AmazonSSMAccess" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.techvk.name
}

resource "aws_key_pair" "eks-key-pair" {
  key_name   = var.key_name
  public_key = tls_private_key.rsa.public_key_openssh
}

resource "tls_private_key" "rsa" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "eks-key" {
  content  = tls_private_key.rsa.private_key_pem
  filename = "${var.org_name}-${var.env}-eks-key.pem"
}

resource "aws_launch_template" "eks_launch_template" {
  name          = "${var.org_name}-${var.env}-ekslaunchtemplate"
  instance_type = var.node_instance_type
  key_name      = aws_key_pair.eks-key-pair.key_name
  
  tags = merge(
    local.common_tags,
    tomap(
      { "Name" = "${var.org_name}-${var.env}-eks-nodegroup" }
    )
  )
  
  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = var.disk_size
      encrypted   = true
      volume_type = "gp3"
    }
  }
  
  tag_specifications {
    resource_type = "volume"
    tags = {
      Name = "${var.org_name}-${var.env}-ekslaunchtemplate"
    }
  }
  
  tag_specifications {
    resource_type = "instance"
    tags = merge(
      local.common_tags,
      tomap(
        { "Name" = "${var.org_name}-${var.env}-system-node-group" }
      )
    )
  }
}

resource "aws_eks_node_group" "system_nodes" {
  cluster_name    = aws_eks_cluster.techvk-eks.name
  node_group_name = "${var.org_name}-${var.env}-system-node-group"
  node_role_arn   = aws_iam_role.techvk.arn
  subnet_ids      = [var.node_subnet_1, var.node_subnet_2, var.node_subnet_3]
  capacity_type   = "SPOT"
  ami_type        = "AL2023_x86_64_STANDARD"
  
  scaling_config {
    desired_size = var.desired_size
    max_size     = var.max_size
    min_size     = var.min_size
  }
  
  launch_template {
    id      = aws_launch_template.eks_launch_template.id
    version = aws_launch_template.eks_launch_template.latest_version
  }

  depends_on = [
    aws_iam_role_policy_attachment.techvk-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.techvk-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.techvk-AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.techvk-AmazonSSMAccess
  ]
}
