# TODO: Preencha os valores padrão ou use terraform.tfvars para sobrescrever

variable "aws_region" {
  description = "Região AWS onde os recursos serão criados"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos recursos"
  type        = string
  default     = "moodle-challenge"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC principal"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ssh_allowed_cidr" {
  description = "CIDR autorizado para acesso SSH à EC2 (use seu IP: x.x.x.x/32)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "ec2_instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.medium"
}

variable "ec2_public_key" {
  description = "Chave pública SSH para acesso à EC2 (conteúdo de ~/.ssh/id_rsa.pub)"
  type        = string
}

variable "db_name" {
  description = "Nome do banco de dados PostgreSQL"
  type        = string
  default     = "moodle"
}

variable "db_username" {
  description = "Usuário do banco de dados PostgreSQL"
  type        = string
  default     = "moodle"
}

variable "db_password" {
  description = "Senha do banco de dados PostgreSQL — use terraform.tfvars, nunca commite"
  type        = string
  sensitive   = true
}
