output "instance_profile_arn" {
  description = "Instance profile ARN for an EC2 launch template."
  value       = module.worker_role.instance_profile_arn
}

output "instance_profile_name" {
  description = "Instance profile name for an EC2 instance."
  value       = module.worker_role.instance_profile_name
}
