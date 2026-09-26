variable "name_prefix" {
  description = "Prefix for all resources"
  type        = string
}
variable "environment" {
  description = "Environment literally, where is deployed and criticy"
  type        = string
}
variable "name" {
  description = "Suffix identifying this specific file system, e.g. the app/service it belongs to"
  type        = string
}
variable "vpc_id" {
  description = "VPC Id where the EFS Security Group is created"
  type        = string
}
variable "subnet_ids" {
  description = "Subnet Ids where EFS Mount Targets are created. Provide one subnet per Availability Zone your ECS capacity providers run in."
  type        = list(string)
}
variable "allowed_security_group_ids" {
  description = "Security Group Ids (typically the ECS capacity provider ASG Security Group, see module.ecs-capacity-provider output capacity_provider_security_group_id) allowed to reach the Mount Targets on port 2049 (NFS)."
  type        = list(string)
  default     = []
}
variable "performance_mode" {
  description = "File system performance mode: generalPurpose or maxIO"
  type        = string
  default     = "generalPurpose"
}
variable "throughput_mode" {
  description = "File system throughput mode: bursting, provisioned or elastic"
  type        = string
  default     = "bursting"
}
variable "access_points" {
  description = "Access Points to create, keyed by a short name (e.g. the service that will mount it). Use one Access Point per ECS service so the POSIX path and IAM permissions can be scoped independently instead of sharing the file system root."
  type = map(object({
    path        = string
    owner_uid   = number
    owner_gid   = number
    permissions = string
  }))
  default = {}
}
