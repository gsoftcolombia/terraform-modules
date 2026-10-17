# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- `module.efs`: new module to create an EFS file system, Mount Targets and Access Points for
  stateful workloads.
- `module.ecs-service`: new `efs_volumes` variable to mount EFS Access Points (from `module.efs`)
  into the service container, plus the required task role IAM permissions. See the "EFS-backed
  persistent volumes" section in the module README for the bootstrap caveat caused by the
  `container_definitions` `ignore_changes` lifecycle rule.

- `module.ecs-service`: new `load_balancer_arn` output, so callers can attach resources such as an
  AWS WAF Web ACL association to the service's ALB.

### Fixed
- `module.ecs-capacity-provider`: increased `http_put_response_hop_limit` from 1 to 2. With hop limit 1, containers on the ECS EC2 instances could not reach the instance metadata service through the docker bridge network hop, causing `401 Unauthorized` errors when retrieving instance profile credentials (e.g. AWS SES send failures).

## [1.0.0] – 2026-02-28


### Changed
- Made `module.networking.key_pair` optional (breaking change)
  - Before upgrading, run: `terraform state mv aws_key_pair.this aws_key_pair.this[0]` to update tfstate
- Made `module.ecs-capacity-provider.key_pair_name` optional.
- Made force_delete on the ASG for `module.ecs-capacity-provider`.
- Fix on `module.ecr` removed hardcoded prefix, using `name_prefix` instead.
  - Breaking change. Pending to test how to prevent issues.
- Refactor in `module.github-iam-oidc`, removed hardcoded prefix, using `name_prefix` instead.
  - Breaking change. Pending to test how to prevent issues.

### Security
- (any security fixes)
