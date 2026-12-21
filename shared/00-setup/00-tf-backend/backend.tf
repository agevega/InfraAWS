# En una cuenta nueva el bucket aún no existe: comenta este bloque antes del
# primer apply y migra después el state a S3. Pasos en README.md (Despliegue).

terraform {
  backend "s3" {
    bucket       = "agevegacom-terraform-state"
    key          = "shared/00-setup/00-tf-backend/terraform.tfstate"
    profile      = "terraform"
    region       = "eu-south-2"
    use_lockfile = true
  }
}
