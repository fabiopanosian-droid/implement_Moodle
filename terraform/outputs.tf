# TODO: Adicione outputs extras conforme necessário

output "ec2_public_ip" {
  description = "IP público da instância EC2"
  value       = module.compute.public_ip
}

output "ec2_public_dns" {
  description = "DNS público da instância EC2 — use para acessar o Moodle"
  value       = module.compute.public_dns
}

output "rds_endpoint" {
  description = "Endpoint completo do RDS (host:porta)"
  value       = module.database.rds_endpoint
}

output "vpc_id" {
  description = "ID da VPC criada"
  value       = module.networking.vpc_id
}
