# Terraform Modules

> [!IMPORTANT]
> Each Terraform Module includes its own documentation please go directly there.

# Release Strategy

We use long-lived release branches to manage breaking changes independently:
- `v1.x` - All v1.x minor releases
- `v2.x` - All v2.x minor releases
- etc.

Each branch has its own maintenance lifecycle and deprecation timeline.

## External Module Versions

External modules are pinned to full Git commit SHAs, with their corresponding
release versions recorded next to the sources:

| Module | Version | Commit SHA |
| --- | --- | --- |
| [ECR](https://github.com/terraform-aws-modules/terraform-aws-ecr) | v1.7.1 | `c15cb78294a712f69e98fd2caeb01ca272f4c9bf` |
| [ECS](https://github.com/terraform-aws-modules/terraform-aws-ecs) | v5.11.4 | `3b70e1e46e1b96a2da7fbfe6e2c11d44009607f1` |
| [Autoscaling](https://github.com/terraform-aws-modules/terraform-aws-autoscaling) | v8.0.1 | `72561e6e0062a3a57b13fc759d358012ecc9bef8` |
| [Security group](https://github.com/terraform-aws-modules/terraform-aws-security-group) | v5.2.0 | `eb9fb97125c6fd9556287193150a628cdddf5c4d` |
| [VPC](https://github.com/terraform-aws-modules/terraform-aws-vpc) | v5.13.0 | `e226cc15a7b8f62fd0e108792fea66fa85bcb4b9` |
| [Aurora](https://github.com/terraform-aws-modules/terraform-aws-rds-aurora) | v9.13.0 | `592cb15809bde8eed2a641ba5971ec665c9b4397` |

Review and update the version, SHA, and this table together when upgrading.

## How to Contribute Changes

1. Identify which major version branch your changes target (e.g., `v1.x`)
2. Create a feature branch from that release branch
3. Open a Pull Request against the release branch
4. After approval and merge, the change is ready for release

## How to Release

1. Update `CHANGELOG.md` with merged changes
2. Commit: `git commit -am "Release v1.1.0"`
3. Tag: `git tag v1.1.0` (created on the release branch)
4. Push: `git push origin v1.x && git push origin v1.1.0`
5. GitHub Actions automatically creates the release with CHANGELOG.md as release notes

## Branch Management and Development Process

- The files you find outside of the modules folder are corresponding to the development environment, those terraform files can be applied by running the terraform-apply workflow into the sandbox account for further tests.
- All feature work → PR → release branch → tag
- Never work directly on release branches
- Each release branch is independently maintained

# Current Limitations & Future Work

- The infra repo needs to define a `power-access-ecs-tasks` as policy and it is too wide.
- There are unmanaged dependencies between `local.github_repositories` and `local.ecr_repositories`
- The infra repo needs to create a global security group for schedule tasks.
