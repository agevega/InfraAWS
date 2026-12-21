data "terraform_remote_state" "dns_zone" {
  backend = "s3"

  config = {
    bucket  = local.state_bucket_name
    key     = local.dns_zone_state_key
    profile = var.aws_profile
    region  = var.aws_region
  }
}
