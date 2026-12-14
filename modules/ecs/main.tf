module "ecs_cluster" {
  # terraform-aws-modules/ecs/aws v5.11.4
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-ecs.git//modules/cluster?ref=3b70e1e46e1b96a2da7fbfe6e2c11d44009607f1"

  cluster_name = "${var.name_prefix}-cluster"

  cluster_configuration = {
    execute_command_configuration = {
      logging = "OVERRIDE"
      log_configuration = {
        cloud_watch_log_group_name = "/aws/ecs/cluster"
      }
    }
  }
  cloudwatch_log_group_name              = "/aws/ecs/cluster"
  cloudwatch_log_group_retention_in_days = 14
  cluster_settings = {
    name  = "containerInsights"
    value = var.enable_container_insights ? "enabled" : "disabled"
  }
  # By default if there is no capacity provider specified,
  # it will use FARGATE, so no EC2 will be affected.
  default_capacity_provider_use_fargate = false # in false during tests

}