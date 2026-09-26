output "file_system_id" {
  value = aws_efs_file_system.this.id
}
output "file_system_arn" {
  value = aws_efs_file_system.this.arn
}
output "security_group_id" {
  value = aws_security_group.this.id
}
output "access_point_ids" {
  description = "Map of access point name (key of var.access_points) to its Access Point Id, for use as ecs-service's efs_volumes[].access_point_id"
  value       = { for k, v in aws_efs_access_point.this : k => v.id }
}
output "access_point_arns" {
  description = "Map of access point name to its ARN"
  value       = { for k, v in aws_efs_access_point.this : k => v.arn }
}
