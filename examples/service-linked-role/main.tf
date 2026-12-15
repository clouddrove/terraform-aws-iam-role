provider "aws" {
  region = "us-east-1"
}

module "autoscaling_role" {
  source = "../../"

  name        = "workers"
  environment = "example"
  description = "Service-linked role for the worker Auto Scaling group."

  service_linked_role = {
    aws_service_name = "autoscaling.amazonaws.com"
    custom_suffix    = "example-workers"
  }
}
