module "main_vpc" {
  # terraform-aws-modules/vpc/aws v5.13.0
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-vpc.git?ref=e226cc15a7b8f62fd0e108792fea66fa85bcb4b9"

  name = "${var.name_prefix}-vpc"
  cidr = var.cidr_range

  azs             = var.azs
  public_subnets  = var.public_subnets_values
  private_subnets = var.private_subnets_values

  enable_nat_gateway = var.enable_nat_gateway

  map_public_ip_on_launch = true
  create_igw              = true

}

resource "aws_key_pair" "this" {
  count      = var.key_pair_name != null && var.key_pair_name != "" ? 1 : 0
  key_name   = var.key_pair_name
  public_key = var.key_pair_pkey
}