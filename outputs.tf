output "frontend_public_ip" {
  description = "IP publique du frontend (SSH, bastion, A record)"
  value       = aws_instance.frontend.public_ip
}

output "streamer_private_ip" {
  description = "IP privee du streamer (cible Ansible via ProxyJump)"
  value       = aws_instance.streamer.private_ip
}

output "domain_name" {
  value = var.domain_name
}