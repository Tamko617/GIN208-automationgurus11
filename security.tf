# ============ Security Groups ============
resource "aws_security_group" "frontend" {
  name        = "frontend-sg"
  description = "Frontend: HTTPS public, SSH admin, RTMP ingest, NAT"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "frontend-sg" }
}

resource "aws_security_group" "streamer" {
  name        = "streamer-sg"
  description = "Streamer: aucun ingress public, SSH via bastion seulement"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "streamer-sg" }
}

# ============ Frontend — INGRESS ============
resource "aws_vpc_security_group_ingress_rule" "frontend_https" {
  security_group_id = aws_security_group.frontend.id
  description       = "HTTPS depuis Internet"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "frontend_ssh" {
  security_group_id = aws_security_group.frontend.id
  description       = "SSH depuis IP admin uniquement"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "frontend_rtmp" {
  security_group_id            = aws_security_group.frontend.id
  description                  = "RTMP pousse par le streamer"
  referenced_security_group_id = aws_security_group.streamer.id   
  ip_protocol                  = "tcp"
  from_port                    = 1935
  to_port                      = 1935
}

resource "aws_vpc_security_group_ingress_rule" "frontend_nat" {
  security_group_id = aws_security_group.frontend.id
  description       = "Trafic forwarde du subnet prive (fonction NAT)"
  cidr_ipv4         = var.private_subnet_cidr  
  ip_protocol       = "-1"                    
}

# ============ Frontend — EGRESS ============
resource "aws_vpc_security_group_egress_rule" "frontend_all" {
  security_group_id = aws_security_group.frontend.id
  description       = "Sortie totale (service web + role NAT)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# ============ Streamer — INGRESS ============
resource "aws_vpc_security_group_ingress_rule" "streamer_ssh" {
  security_group_id            = aws_security_group.streamer.id
  description                  = "SSH via le frontend (ProxyJump Ansible)"
  referenced_security_group_id = aws_security_group.frontend.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

# ============ Streamer — EGRESS ============
resource "aws_vpc_security_group_egress_rule" "streamer_all" {
  security_group_id = aws_security_group.streamer.id
  description       = "Sortie totale (routee vers le NAT du frontend)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
