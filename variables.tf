#Module      : LABEL
#Description : Terraform label module variables
variable "name" {
  type        = string
  default     = ""
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "repository" {
  type        = string
  default     = ""
  description = "https://github.com/clouddrove/terraform-aws-iam-role"
}

variable "environment" {
  type        = string
  default     = ""
  description = "Environment (e.g. `prod`, `dev`, `staging`)."
}

variable "label_order" {
  type        = list(any)
  default     = ["name", "environment"]
  description = "Label order, e.g. `name`,`application`."
}

variable "managedby" {
  type        = string
  default     = "hello@clouddrove.com"
  description = "ManagedBy, eg 'CloudDrove'"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags to apply to all resources managed by the module (merged with module.labels.tags via extra_tags)."
}

# Module      : Iam Role
# Description : Terraform Iam Role module variables.
variable "enabled" {
  type        = bool
  default     = true
  description = "Whether to create Iam role."
}

variable "instance_profile" {
  description = "Set to {} to create an EC2 instance profile using the standard IAM role's name and path. Override either field if needed."
  type = object({
    name = optional(string)
    path = optional(string)
  })
  default = null

  validation {
    condition     = var.instance_profile == null || (var.service_linked_role == null && !var.oidc_enabled && var.provider_url == "")
    error_message = "Instance profiles require a standard IAM role. Omit instance_profile for service-linked and GitHub OIDC roles."
  }
}

variable "service_linked_role" {
  description = "Create a service-linked role for the specified AWS service. Only set custom_suffix for services that support it."
  type = object({
    aws_service_name = string
    custom_suffix    = optional(string)
  })
  default = null

  validation {
    condition     = var.service_linked_role == null ? true : try(trimspace(var.service_linked_role.aws_service_name) != "", false)
    error_message = "Provide a non-empty aws_service_name for the service-linked role."
  }

  validation {
    condition     = var.service_linked_role == null || (!var.oidc_enabled && var.provider_url == "")
    error_message = "Use separate module instances for service-linked and GitHub OIDC roles."
  }

  validation {
    condition     = var.service_linked_role == null ? true : (!var.policy_enabled && length(var.managed_policy_arns) == 0 && var.assume_role_policy == null)
    error_message = "AWS manages the trust and permissions of service-linked roles. Omit assume_role_policy, policy_enabled and managed_policy_arns."
  }
}

variable "assume_role_policy" {
  type        = string
  default     = null
  sensitive   = true
  description = "Whether to create Iam role."
}

variable "force_detach_policies" {
  type        = bool
  default     = true
  description = "Whether to force detaching any policies the role has before destroying it."
}

variable "path" {
  type        = string
  default     = "/"
  description = "The path to the role."
}

variable "description" {
  type        = string
  default     = ""
  description = "The description of the role."
}

variable "max_session_duration" {
  type        = number
  default     = 3600
  description = "The maximum session duration (in seconds) that you want to set for the specified role. If you do not specify a value for this setting, the default maximum of one hour is applied. This setting can have a value from 1 hour to 12 hours."
}

variable "permissions_boundary" {
  type        = string
  default     = ""
  description = "The ARN of the policy that is used to set the permissions boundary for the role."
  sensitive   = true
}

variable "policy" {
  type        = string
  default     = null
  description = "The policy document."
  sensitive   = true
}

variable "policy_enabled" {
  type        = bool
  default     = false
  description = "Whether to Attach Iam policy with role."
}

variable "policy_arn" {
  type        = string
  default     = ""
  description = "The ARN of the policy you want to apply."
  sensitive   = true
}
variable "managed_policy_arns" {
  type        = list(any)
  default     = []
  description = "Set of exclusive IAM managed policy ARNs to attach to the IAM role"
}

##-----------------------------------------------------------------------------
## GitHub OIDC role variables (only used when oidc_enabled = true)
##-----------------------------------------------------------------------------

variable "oidc_enabled" {
  type        = bool
  default     = false
  description = "When true, creates a GitHub OIDC IAM role via the aws_github_oidc_role sub-module instead of the generic IAM role."
}

variable "provider_url" {
  type        = string
  default     = ""
  description = "The URL of the GitHub OIDC identity provider."
}

variable "oidc_provider_exists" {
  type        = bool
  default     = true
  description = "Set to true if the GitHub OIDC provider already exists in the account."
}

variable "oidc_github_repos" {
  type        = list(string)
  default     = []
  description = "GitHub repository names in org/repo format allowed to assume the OIDC role. The first entry is also used as the repository tag on the IAM role."
}

variable "policy_arns" {
  type        = list(string)
  default     = []
  description = "List of IAM managed policy ARNs to attach to the OIDC role."
}

variable "oidc_thumbprint_list" {
  type        = list(string)
  default     = []
  description = "Custom thumbprint list for the OIDC provider (leave empty to auto-fetch)."
}

variable "custom_assume_role_policy" {
  type        = string
  default     = ""
  description = "Custom JSON assume-role policy for the OIDC role. Overrides the auto-generated policy."
  sensitive   = true
}
