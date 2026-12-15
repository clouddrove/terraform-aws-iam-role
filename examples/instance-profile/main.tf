provider "aws" {
  region = "ca-central-1"
}

module "worker_role" {
  source = "../../"

  name             = "worker"
  environment      = "example"
  instance_profile = {}

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}
