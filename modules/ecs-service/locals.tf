locals {
  account_id = var.aws_account_id
  aws_region = var.aws_region

  efs_file_system_arns = distinct([
    for v in var.efs_volumes : "arn:aws:elasticfilesystem:${local.aws_region}:${local.account_id}:file-system/${v.file_system_id}"
  ])

  efs_access_point_arns = distinct([
    for v in var.efs_volumes : "arn:aws:elasticfilesystem:${local.aws_region}:${local.account_id}:access-point/${v.access_point_id}"
    if v.access_point_id != ""
  ])

  # Grants the task role permission to mount/write the EFS volumes declared in var.efs_volumes,
  # scoped to specific Access Points when one is used instead of the raw file system root.
  efs_iam_statements = length(var.efs_volumes) == 0 ? [] : [
    merge(
      {
        Effect   = "Allow"
        Action   = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientWrite"]
        Resource = local.efs_file_system_arns
      },
      length(local.efs_access_point_arns) > 0 ? {
        Condition = {
          StringEquals = {
            "elasticfilesystem:AccessPointArn" = local.efs_access_point_arns
          }
        }
      } : {}
    )
  ]
}
