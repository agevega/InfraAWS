# CloudFront solo admite certificados emitidos en us-east-1
resource "aws_acm_certificate" "this" {
  region = "us-east-1"

  domain_name               = local.domain_name
  subject_alternative_names = ["*.${local.domain_name}"]
  validation_method         = "DNS"

  tags = {
    Name = "${local.name_prefix}-cert"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Un dominio y su comodín (agevega.com y *.agevega.com) comparten registro de
# validación: se agrupan por dominio base para que cada CNAME tenga un único recurso
resource "aws_route53_record" "validation" {
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options :
    trimprefix(dvo.domain_name, "*.") => dvo...
  }

  zone_id = data.terraform_remote_state.dns_zone.outputs.zone_id
  name    = each.value[0].resource_record_name
  type    = each.value[0].resource_record_type
  ttl     = 60
  records = [each.value[0].resource_record_value]
}

# Hace que el apply espere hasta que ACM emita el certificado
resource "aws_acm_certificate_validation" "this" {
  region = "us-east-1"

  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for record in aws_route53_record.validation : record.fqdn]
}
