# ecs-service

## ToDos: Current Known Issues

- When an ECS service is destroyed, it is required a force stop of the containers or termination of EC2 instances.

## Naming convention

In this Module, the unique identifier for cloud resources is `${var.name_prefix}-${var.environment}-${var.service_name}`

## Logging

This service use CloudWatch for logging, a new LogGroup will be created.

## CodeDeploy

CodeDeploy is used to deploy a new version of the ECS Service, essentially a new version is defined in the context of a new 
version of the Docker Image (code change). 

In that regards, this terraform module defines the initial setup, but it doesnt manage the new version deployments. The approach 
for new deployments includes GitHub Actions that will be executed in the moment the web application changes and a new commit is merged to main branch. 

Since there is another actor for making changes (GithubActions) there might be drifts between what you see in tf and what you see in aws. This is not a problem, this Module contains lifecycle blocks to prevent accidental changes during infrastructure changes.

## Permissions to the Container

The resource `"aws_iam_policy" "task"` contains the default policy granting some permissions to the container. The intention is not to modify or add more permissions in this policy rather than adding additional policies by using `var.container_additional_iam_policy_arn`

## EFS-backed persistent volumes

Set `var.efs_volumes` to mount one or more EFS Access Points (created with `module.efs`) into the container. This adds a task-level `volume` block (`efs_volume_configuration`) plus a matching `mountPoints` entry, and grants the task role `elasticfilesystem:ClientMount`/`ClientWrite` (scoped to the given Access Point when one is used).

```hcl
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
```

Data safety is not affected by task definition churn: the EFS file system is external, persistent
storage, so every new revision (Terraform or GitHub Actions) keeps pointing at the same data as long
as the `volume`/`mountPoints` names stay the same.

**Bootstrap order matters** because of the `container_definitions` `ignore_changes` above:

- **Brand new service** (no CI/CD deploy has happened yet): just set `efs_volumes` before the first
  `terraform apply`. The initial `container_definitions` (dummy image) already includes the
  `mountPoints`, and every later GitHub Actions deploy preserves them automatically since it only
  overwrites `image`/`environment` on the container.
- **Already-deployed service**: Terraform can freely create/update the `volume` block (it's not
  ignored), but it can no longer write `mountPoints` into `container_definitions` for that resource.
  To retrofit an existing service, temporarily remove `container_definitions` from the
  `ignore_changes` list, run `terraform apply` once so the `mountPoints` get written, then restore
  `ignore_changes` before the next GitHub Actions deploy runs.
- Remember to allow the ECS capacity provider's Security Group into the EFS Security Group (see
  `module.efs`'s `allowed_security_group_ids`) — the container instances need NFS (port 2049) access
  to the mount targets.

## Load balancing and Ports

This module creates:

- DNS Record
- ACM SSL Certificate
- LoadBalancer

The load balancer can contain two ports:

- 80 which can be enabled by using `var.expose_port_80`. This is HTTP protocol and will redirect to the HTTPS port.
- `var.service_port` which is the HTTPS port.

## Architectural Decisions

- We are using EC2 instead of FARGATE for ECS Services: Fargate is more expensive for long service executions
- We are using bridge network instead of awsvpc: awsvpc requires a new ENI for each replica, small instances (t3a.micro) has a very limited amount of ENI instances, meaning we can't deploy more services in the same instance.