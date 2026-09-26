# efs

Creates an EFS file system with Mount Targets in the given subnets, a Security Group restricting
NFS (port 2049) access to a set of allow-listed Security Groups, and optionally one or more Access
Points for per-service POSIX isolation.

This module only creates the durable storage. To actually mount it into a container, pass its
outputs into `module.ecs-service`'s `efs_volumes` variable (see that module's README).

## Usage

```hcl
module "app_data" {
  source = "github.com/gsoftcolombia/terraform-modules//modules/efs?ref=v1.x"

  name_prefix = local.name_prefix
  environment = "prod"
  name        = "my-app"

  vpc_id     = module.networking.vpc_id
  subnet_ids = module.networking.vpc_private_subnet_ids

  # Only the ECS hosts in this capacity provider can mount the file system
  allowed_security_group_ids = [module.ecs_cp_default.capacity_provider_security_group_id]

  access_points = {
    uploads = {
      path        = "/uploads"
      owner_uid   = 1000
      owner_gid   = 1000
      permissions = "0755"
    }
  }
}

module "prod_services" {
  # ...
  efs_volumes = [
    {
      name            = "my-app-uploads"
      file_system_id  = module.app_data.file_system_id
      access_point_id = module.app_data.access_point_ids["uploads"]
      root_directory  = ""
      container_path  = "/var/www/apps/app/uploads"
      read_only       = false
    }
  ]
}
```

## Architectural Decisions

- One Access Point per service/path is recommended over sharing the raw file system root: it lets
  IAM permissions (`elasticfilesystem:AccessPointArn` condition) and the POSIX owner/permissions be
  scoped per consumer instead of granting every mounting task access to the whole file system.
- Transit encryption is always enabled by the consumer (`ecs-service`'s `efs_volumes`), which is
  required for IAM authorization (`authorization_config.iam = "ENABLED"`) when using Access Points.
- The ECS EC2 capacity providers already run the ECS-optimized Amazon Linux 2 AMI, which ships with
  `amazon-efs-utils`, so no AMI/user-data change is required to mount EFS volumes.
- Backups (AWS Backup plan/vault for the file system) are intentionally not included here yet.
