provider "aws" {
  region = "ca-central-1"
}

module "iam_role" {
  source      = "../../"
  name        = "clouddrove"
  environment = "test"
  label_order = ["environment", "name"]
}
