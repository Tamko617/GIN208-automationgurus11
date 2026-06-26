data "aws_route53_zone" "main" {
  name         = var.dns_zone
  private_zone = false
}

resource "aws_route53_record" "frontend" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name           
  type    = "A"
  ttl     = 300
  records = [aws_instance.frontend.public_ip]
}