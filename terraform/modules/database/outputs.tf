# TODO: Adicione outputs extras se precisar expor mais atributos do banco

output "rds_endpoint" {
  description = "Endpoint completo do RDS (host:porta)"
  value       = aws_db_instance.main.endpoint
}

output "rds_address" {
  description = "Host do RDS sem a porta — usado pelo Moodle como MOODLE_DATABASE_HOST"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "Porta do RDS"
  value       = aws_db_instance.main.port
}
