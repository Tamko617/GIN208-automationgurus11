variable "aws_region" {
  description = "Région AWS cible"
  type        = string
  default     = "us-east-2"         
}

variable "aws_profile" {
  description = "Profil AWS CLI (session SSO)"
  type        = string
  default     = "DevopsLab-708113109960"              
}

variable "vpc_cidr" {
  description = "Bloc CIDR du VPC"
  type        = string
  default     = "192.168.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR du subnet public (Web Frontend)"
  type        = string
  default     = "192.168.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR du subnet privé (Video Streamer)"
  type        = string
  default     = "192.168.2.0/24"
}

variable "admin_ip" {
  description = "IP admin autorisée en SSH, au format CIDR /32"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
  default     = "t2.micro"
}

variable "domain_name" {
  description = "FQDN du Web Frontend (enregistrement Route53)"
  type        = string
}

variable "dns_zone" {
  description = "Nom de la hosted zone Route53 (sans point final)"
  type        = string
  default     = "devops.intuitivelabs.net"
}
