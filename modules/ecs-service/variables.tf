variable "name_prefix" {
  description = "Prefix for all resources, this usually should go with the name of the project, this is used in combination with execution_name"
  type        = string
}
variable "environment" {
  description = "Task Environment"
  type        = string
}
variable "aws_region" {
  description = "AWS region used to build resource ARNs and logging settings"
  type        = string
}
variable "aws_account_id" {
  description = "AWS account ID used to build IAM policy resource ARNs"
  type        = string
}
variable "service_name" {
  description = "The suffix of majority of resources, you may want to run the same image, multiple times, set a name of this specific execution"
  type        = string
}
variable "vpc_id" {
  type        = string
  description = "VPC Id"
}

variable "cluster_arn" {
  description = "ECS Cluster ARN"
  type        = string
}
variable "cluster_name" {
  description = "ECS Cluster Name"
  type        = string
}
variable "ecr_repository" {
  description = "ECR Repo where the docker images are located"
  type        = string
}
variable "task_memory" {
  description = "Initial configuration, Memory limit in MBs for this container task, considering that a scheduled task only use one container, the configuration is defined in the task level."
  type        = number
  default     = 10
}
variable "task_cpu" {
  description = "Initial configuration, CPU limit for this container task, considering that a scheduled task only use one container, the configuration is defined in the task level."
  type        = number
  default     = 256
}
variable "public_subnet_ids" {
  description = "List of Subnet Ids where the task will be running."
  type        = list(string)
}
variable "private_subnet_ids" {
  description = "List of Subnet Ids where the task will be running."
  type        = list(string)
}
variable "service_health_check" {
  description = "Configuration for target group health check"
  type = object({
    path                = string
    interval            = number
    timeout             = number
    healthy_threshold   = number
    unhealthy_threshold = number
    matcher             = string
  })
  default = {
    path                = "/"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-299"
  }
}
variable "service_capacity_provider_strategy" {
  description = "Capacity provider strategy definition"
  type = object({
    capacity_provider = string
    base              = number
    weight            = number
  })
  default = {
    capacity_provider = "general_1"
    base              = 1
    weight            = 1
  }
}

variable "service_port" {
  description = "Port used by the ELB for HTTPS, Container Image should use Port 80 but this will never be exposed."
  type        = number
  default     = 443
}

variable "expose_port_80" {
  description = "Determines whether the ELB will expose port 80 or not."
  type        = bool
  default     = false
}

variable "additional_policy_statements" {
  description = "Inline IAM policy statements merged into the service task policy. Use this instead of container_additional_iam_policy_arns when the policy is new and its ARN would be unknown at plan time."
  type        = list(any)
  default     = []
}
variable "hosted_zone_id" {
  description = "Hosted Zone ID"
  type        = string
}
variable "service_dns_name" {
  description = "DNS for the WebApp Service"
  type        = string
}
variable "desired_count" {
  description = "Desired Count of Task Replicas"
  type        = number
  default     = 1
}
variable "lb_idle_timeout" {
  description = "Idle timeout for the load balancer"
  type        = number
  default     = 60
}
variable "autoscaling_min_tasks" {
  description = "The minimum number of tasks for the auto scaling policy, that means that even if the CPU or Memory usage is low, the service will always have at least this number of tasks running"
  type        = number
  default     = 1
}

variable "autoscaling_max_tasks" {
  description = "Based on different policies, if the task utilization is high, the service will scale up to this maximum number of tasks, if the utilization is low, it will scale down to the minimum number of tasks defined in autoscaling_min_tasks"
  type        = number
  default     = 4
}

variable "efs_volumes" {
  description = "EFS volumes to mount into the service container (see module.efs). Each entry adds a task-level `volume` (efs_volume_configuration) plus a matching `mountPoints` entry on the container. IMPORTANT: because container_definitions changes are ignored by this module after creation (see README), Terraform can only apply this list before the very first CI/CD deploy of the service; retrofitting an already-deployed service requires the one-time bootstrap described in the README."
  type = list(object({
    name            = string
    file_system_id  = string
    access_point_id = string # set to "" to mount the file system root without an Access Point
    root_directory  = string # ignored when access_point_id is set; "/" is used when left empty
    container_path  = string
    read_only       = bool
  }))
  default = []
}
