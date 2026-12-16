##-----------------------------------------------------------------------------
## Labels module callled that will be used for naming and tags.
##-----------------------------------------------------------------------------
module "labels" {
  source  = "clouddrove/labels/aws"
  version = "1.3.1"

  enabled     = var.enabled
  name        = var.name
  repository  = var.repository
  environment = var.environment
  managedby   = var.managedby
  label_order = var.label_order
  extra_tags  = var.tags
}

locals {
  create_service_linked_role = var.enabled && var.service_linked_role != null
  create_oidc                = var.enabled && !local.create_service_linked_role && var.oidc_enabled
  create_role                = var.enabled && !local.create_service_linked_role && !var.oidc_enabled && var.provider_url == ""
}

# AWS supplies the role name, trust policy and permissions for this service.
resource "aws_iam_service_linked_role" "default" {
  count = local.create_service_linked_role ? 1 : 0

  aws_service_name = var.service_linked_role.aws_service_name
  custom_suffix    = var.service_linked_role.custom_suffix
  description      = var.description
  tags             = module.labels.tags
}

##-----------------------------------------------------------------------------
## Below resource will deploy IAM role in AWS environment.
##-----------------------------------------------------------------------------
resource "aws_iam_role" "default" {
  count                 = local.create_role ? 1 : 0
  name                  = module.labels.id
  assume_role_policy    = coalesce(var.assume_role_policy, data.aws_iam_policy_document.default_assume_role[0].json)
  force_detach_policies = var.force_detach_policies
  path                  = var.path
  description           = var.description
  max_session_duration  = var.max_session_duration
  permissions_boundary  = var.permissions_boundary
  tags                  = module.labels.tags
}

resource "aws_iam_instance_profile" "default" {
  count = local.create_role && var.instance_profile != null ? 1 : 0

  name = coalesce(var.instance_profile.name, aws_iam_role.default[0].name)
  path = coalesce(var.instance_profile.path, var.path)
  role = aws_iam_role.default[0].name
  tags = module.labels.tags
}

##-----------------------------------------------------------------------------
## GitHub OIDC role — delegated to the internal sub-module when oidc_enabled.
##-----------------------------------------------------------------------------
module "github_oidc_role" {
  source = "./modules/aws_github_oidc_role"
  count  = local.create_oidc ? 1 : 0

  name                      = var.name
  environment               = var.environment
  managedby                 = var.managedby
  label_order               = var.label_order
  provider_url              = var.provider_url
  oidc_provider_exists      = var.oidc_provider_exists
  oidc_github_repos         = var.oidc_github_repos
  policy_arns               = var.policy_arns
  oidc_thumbprint_list      = var.oidc_thumbprint_list
  custom_assume_role_policy = var.custom_assume_role_policy
  max_session_duration      = var.max_session_duration
}

##-----------------------------------------------------------------------------
## Below resource will deploy IAM policy and attach it to above created IAM role.
##-----------------------------------------------------------------------------
resource "aws_iam_role_policy" "default" {
  count  = local.create_role && var.policy_enabled && var.policy_arn == "" ? 1 : 0
  name   = format("%s-policy", module.labels.id)
  role   = aws_iam_role.default[0].id
  policy = var.policy
}

##-----------------------------------------------------------------------------
## Below resource will attach IAM policy to above created IAM role.
##-----------------------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "default" {
  count      = local.create_role && var.policy_enabled && var.policy_arn != "" ? 1 : 0
  role       = aws_iam_role.default[0].id
  policy_arn = var.policy_arn
}

##-----------------------------------------------------------------------------
## Below resource will attach managed policies arn to IAM role
##-----------------------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "managed_policy" {
  for_each   = local.create_role ? toset(var.managed_policy_arns) : []
  role       = aws_iam_role.default[0].id
  policy_arn = each.value
}
