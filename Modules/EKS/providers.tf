provider "kubernetes" {
  host                   = aws_eks_cluster.techvk-eks.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.techvk-eks.certificate_authority[0].data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      aws_eks_cluster.techvk-eks.name,
      "--region",
      "ap-south-1"
    ]
  }
}

provider "helm" {
  kubernetes {
    host                   = aws_eks_cluster.techvk-eks.endpoint
    cluster_ca_certificate = base64decode(aws_eks_cluster.techvk-eks.certificate_authority[0].data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name",
        aws_eks_cluster.techvk-eks.name,
        "--region",
        "ap-south-1"
      ]
    }
  }
}

provider "kubectl" {
  host                   = aws_eks_cluster.techvk-eks.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.techvk-eks.certificate_authority[0].data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      aws_eks_cluster.techvk-eks.name,
      "--region",
      "ap-south-1"
    ]
  }
} 