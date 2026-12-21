output "certificate_arn" {
  description = "ARN of the validated ACM certificate (us-east-1)"
  value       = aws_acm_certificate_validation.this.certificate_arn
}

output "validation_route53_record_fqdns" {
  description = "Fully qualified domain names of the DNS validation records"
  value       = [for record in aws_route53_record.validation : record.fqdn]
}
