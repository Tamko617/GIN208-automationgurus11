# ============ Data sources ============
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]   
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_iam_instance_profile" "r53" {
  name = "r53-devops"              
}

# ============ Key pair ============
resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "this" {
  key_name   = "ssh-key"
  public_key = tls_private_key.this.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.this.private_key_pem
  filename        = "${path.module}/ssh-key.pem"
  file_permission = "0400"         
}

# ============ Web Frontend (public + bastion + NAT) ============
resource "aws_instance" "frontend" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.frontend.id]
  key_name                    = aws_key_pair.this.key_name
  associate_public_ip_address = true
  source_dest_check           = false   
  iam_instance_profile        = data.aws_iam_instance_profile.r53.name

  user_data = <<-EOF
    #!/bin/bash
    set -euxo pipefail
    echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/99-nat.conf
    sysctl -p /etc/sysctl.d/99-nat.conf
    IFACE=$(ip route show default | awk '/default/ {print $5; exit}')
    iptables -t nat -A POSTROUTING -s ${var.private_subnet_cidr} -o "$IFACE" -j MASQUERADE
  EOF

  tags = { Name = "automationgurus11-frontend" }
}

# ============ Video Streamer (prive, aucun acces entrant externe) ============
resource "aws_instance" "streamer" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.streamer.id]
  key_name               = aws_key_pair.this.key_name
  tags = { Name = "automationgurus11-streamer" }
}

# ============ Route privee ============
resource "aws_route" "private_default" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.frontend.primary_network_interface_id
}
