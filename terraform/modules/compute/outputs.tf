# TODO: Adicione outputs extras se precisar expor mais atributos da EC2

output "public_ip" {
  description = "IP público da instância EC2"
  value       = aws_instance.moodle.public_ip
}

output "public_dns" {
  description = "DNS público da instância EC2 — acesse o Moodle em http://<public_dns>"
  value       = aws_instance.moodle.public_dns
}

output "instance_id" {
  description = "ID da instância EC2"
  value       = aws_instance.moodle.id
}
