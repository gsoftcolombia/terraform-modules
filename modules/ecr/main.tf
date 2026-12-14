data "aws_caller_identity" "current" {}
locals {
  account_id = data.aws_caller_identity.current.account_id
}
module "ecr" {
  # terraform-aws-modules/ecr/aws v1.7.1
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-ecr.git?ref=c15cb78294a712f69e98fd2caeb01ca272f4c9bf"

  for_each = var.ecr_repositories

  repository_name                   = "${var.name_prefix}-${each.key}"
  repository_image_tag_mutability   = each.value.image_tag_mutability
  repository_image_scan_on_push     = each.value.image_scanning
  repository_lifecycle_policy       = jsonencode(each.value.lifecycle_policy)
  repository_read_write_access_arns = each.value.read_write_access_arns

}