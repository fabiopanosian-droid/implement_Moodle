# TODO: Ajuste os parâmetros dos módulos conforme sua configuração real

module "networking" {
  source = "./modules/networking"

  project_name     = var.project_name
  vpc_cidr         = var.vpc_cidr
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "database" {
  source = "./modules/database"

  project_name       = var.project_name
  private_subnet_ids = module.networking.private_subnet_ids
  sg_db_id           = module.networking.sg_db_id

  db_name     = var.db_name
  db_username = var.db_username
  db_password = var.db_password
}

module "compute" {
  source = "./modules/compute"

  project_name     = var.project_name
  public_subnet_id = module.networking.public_subnet_ids[0]
  sg_app_id        = module.networking.sg_app_id
  ec2_instance_type = var.ec2_instance_type
  ec2_public_key   = var.ec2_public_key

  rds_address  = module.database.rds_address
  rds_port     = module.database.rds_port
  db_name      = var.db_name
  db_username  = var.db_username
  db_password  = var.db_password
}
