terraform {
  backend "s3" {
    bucket       = "agevegacom-terraform-state"
    key          = "shared/01-domain/01-acm-certificate/terraform.tfstate"
    profile      = "terraform"
    region       = "eu-south-2"
    use_lockfile = true
  }
}
