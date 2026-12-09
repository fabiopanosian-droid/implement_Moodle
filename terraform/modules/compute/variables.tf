# TODO: Ajuste os valores padrão conforme sua configuração

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos recursos"
  type        = string
}

variable "public_subnet_id" {
  description = "ID da subnet pública onde a EC2 será criada"
  type        = string
}

variable "sg_app_id" {
  description = "ID do Security Group da EC2"
  type        = string
}

variable "ec2_instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.medium"
}

variable "ec2_public_key" {
  description = "Chave pública SSH para acesso à EC2"
  type        = string
}

variable "rds_address" {
  description = "Host do RDS (sem porta) — injetado no .env do Moodle"
  type        = string
}

variable "rds_port" {
  description = "Porta do RDS — injetado no .env do Moodle"
  type        = number
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
}

variable "db_username" {
  description = "Usuário do banco de dados"
  type        = string
}

variable "db_password" {
  description = "Senha do banco de dados — passada via variável sensível"
  type        = string
  sensitive   = true
}
