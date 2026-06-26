resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/../ansible/inventory.tftpl", {
    frontend_ip         = aws_instance.frontend.public_ip
    frontend_private_ip = aws_instance.frontend.private_ip
    streamer_ip         = aws_instance.streamer.private_ip
    key_path            = abspath("${path.module}/ssh-key.pem")
    domain              = var.domain_name
  })
  filename = "${path.module}/../ansible/inventory.ini"
}
