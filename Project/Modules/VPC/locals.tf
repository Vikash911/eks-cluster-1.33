locals {
  common_tags               = {
    Environment             = var.env
    Created_By_Terraform    = "True"
    CreationDate            = var.creationDate
     }
}