# Task definition is defined here but there might be drifts in AWS
# since the container definition might change, the deployment of a newer version
# is performed in Github Actions by creating a new task definition version and
# triggering a CodeDeploy deployment using aws cli

resource "aws_ecs_task_definition" "task" {
  family = "${var.name_prefix}-${var.environment}-${var.service_name}"
  cpu    = var.task_cpu
  memory = var.task_memory

  requires_compatibilities = ["EC2"]
  skip_destroy             = true

  network_mode = "bridge"

  # role that allows ECS to spin up your task, for example needs permission to ECR to get container image
  execution_role_arn = aws_iam_role.task.arn

  # role that your workload gets to access AWS APIs
  task_role_arn = aws_iam_role.task.arn

  # Task-level EFS volumes, see var.efs_volumes. This attribute is NOT covered by the
  # container_definitions ignore_changes below, so Terraform keeps managing it on every apply.
  dynamic "volume" {
    for_each = var.efs_volumes
    content {
      name = volume.value.name

      efs_volume_configuration {
        file_system_id     = volume.value.file_system_id
        root_directory     = volume.value.access_point_id != "" ? null : (volume.value.root_directory != "" ? volume.value.root_directory : "/")
        transit_encryption = "ENABLED"

        dynamic "authorization_config" {
          for_each = volume.value.access_point_id != "" ? [volume.value.access_point_id] : []
          content {
            access_point_id = authorization_config.value
            iam             = "ENABLED"
          }
        }
      }
    }
  }

  container_definitions = jsonencode([
    {
      name      = "${var.name_prefix}-${var.environment}-${var.service_name}"
      image     = "httpd:latest"
      essential = true
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.this.name
          "awslogs-stream-prefix" = "ecs"
          "awslogs-region"        = local.aws_region
        }
      }
      portMappings = [{
        containerPort = 80
        protocol      = "tcp"
      }]
      mountPoints = [
        for v in var.efs_volumes : {
          sourceVolume  = v.name
          containerPath = v.container_path
          readOnly      = v.read_only
        }
      ]
    }

  ])

  # container_definitions (image, command, env, secrets, mountPoints on an already-live service)
  # is owned by GitHub Actions from here on, see the "EFS-backed volumes" section in the README.
  lifecycle {
    ignore_changes = [container_definitions]
  }
}