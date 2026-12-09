# TODO: Ajuste os valores padrão conforme sua configuração

variable "project_name" {
  description = "Nome do projeto, usado como prefixo nos recursos"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs das subnets privadas para o DB Subnet Group (mínimo 2 AZs)"
  type        = list(string)
}

variable "sg_db_id" {
  description = "ID do Security Group do RDS"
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
  description = "Senha do banco de dados — passe via terraform.tfvars, nunca em texto claro no código"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "Classe da instância RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Armazenamento alocado para o RDS em GB"
  type        = number
  default     = 20
}
