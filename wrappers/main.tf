module "wrapper" {
  source = "../"

  for_each = var.items

  instance_profile    = try(each.value.instance_profile, var.defaults.instance_profile, null)
  assume_role_policy  = try(each.value.assume_role_policy, var.defaults.assume_role_policy, null)
  service_linked_role = try(each.value.service_linked_role, var.defaults.service_linked_role, null)
  name                = try(each.value.name, each.key)
  environment         = try(each.value.environment, var.defaults.environment, "")
  label_order         = try(each.value.label_order, var.defaults.label_order, ["name", "environment"])
}
