locals {
  environment       = "shared"
  environment_short = "shared"
  name_prefix       = "${var.project_name}-${local.environment_short}"

  state_bucket_name  = "${var.project_name}-terraform-state"
  dns_zone_state_key = "${local.environment}/01-domain/00-dns-zone/terraform.tfstate"

  domain_name = data.terraform_remote_state.dns_zone.outputs.domain_name

  common_tags = {
    Project     = var.project_name
    Owner       = var.project_owner
    ManagedBy   = "terraform"
    Environment = local.environment
    Module      = "01-domain/01-acm-certificate"
  }
}
