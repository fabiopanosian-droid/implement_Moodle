# TODO: Revise as configurações do RDS antes de aplicar

# -----------------------------------------------------------------------------
# DB Subnet Group — agrupa as subnets privadas em 2 AZs (obrigatório para RDS)
# -----------------------------------------------------------------------------
resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-db-subnet-group"
  subnet_ids  = var.private_subnet_ids
  description = "Subnet group do RDS nas subnets privadas em 2 AZs"

  tags = {
    Name    = "${var.project_name}-db-subnet-group"
    Project = var.project_name
  }
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL 15 — banco de dados privado do Moodle
# publicly_accessible = false: acesso somente pela EC2 na mesma VPC
# skip_final_snapshot = true: permite terraform destroy sem travar
# -----------------------------------------------------------------------------
resource "aws_db_instance" "main" {
  identifier        = "${var.project_name}-db"
  engine            = "postgres"
  engine_version    = "15"
  instance_class    = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  storage_type      = "gp2"

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.sg_db_id]

  publicly_accessible = false
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name    = "${var.project_name}-db"
    Project = var.project_name
  }
}
