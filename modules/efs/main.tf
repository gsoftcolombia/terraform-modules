resource "aws_efs_file_system" "this" {
  creation_token   = "${var.name_prefix}-${var.environment}-${var.name}"
  encrypted        = true
  performance_mode = var.performance_mode
  throughput_mode  = var.throughput_mode

  tags = {
    Name = "${var.name_prefix}-${var.environment}-${var.name}"
  }
}

resource "aws_efs_mount_target" "this" {
  for_each = toset(var.subnet_ids)

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = each.value
  security_groups = [aws_security_group.this.id]
}

# Only the ECS capacity providers listed in allowed_security_group_ids can reach this file system over NFS.
resource "aws_security_group" "this" {
  name        = "${var.name_prefix}-${var.environment}-${var.name}-efs"
  description = "Allows NFS access to the ${var.name} EFS file system from authorized ECS capacity providers"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "nfs" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  description                  = "Allow NFS from ${each.value}"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_efs_access_point" "this" {
  for_each = var.access_points

  file_system_id = aws_efs_file_system.this.id

  posix_user {
    uid = each.value.owner_uid
    gid = each.value.owner_gid
  }

  root_directory {
    path = each.value.path

    creation_info {
      owner_uid   = each.value.owner_uid
      owner_gid   = each.value.owner_gid
      permissions = each.value.permissions
    }
  }

  tags = {
    Name = "${var.name_prefix}-${var.environment}-${var.name}-${each.key}"
  }
}
