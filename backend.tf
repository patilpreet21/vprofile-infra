terraform {
  backend "s3" {
    bucket = "project-gitops"
    key    = "eks/terraform.tfstate"
    region = "us-east-1"
  }
}
