# Requirements — Módulo networking

## Contexto

O módulo `networking` é responsável por toda a camada de rede da infraestrutura AWS do Moodle. Ele é o primeiro módulo a ser aplicado, pois os módulos `compute` e `database` dependem dos seus outputs (IDs de subnets e security groups).

## Requisitos

### 1. VPC
- Criar uma VPC com bloco CIDR configurável via variável (padrão: `10.0.0.0/16`)
- Habilitar DNS hostnames (`enable_dns_hostnames = true`) para que a EC2 receba um DNS público
- Região: `us-east-1` (restrição do AWS Learn Lab)

### 2. Subnets públicas
- Criar pelo menos 2 subnets públicas em Availability Zones diferentes (`us-east-1a` e `us-east-1b`)
- CIDRs: `10.0.1.0/24` e `10.0.2.0/24`
- `map_public_ip_on_launch = true` para que a EC2 receba IP público automaticamente
- Hospedam a instância EC2

### 3. Subnets privadas
- Criar pelo menos 2 subnets privadas em Availability Zones diferentes (`us-east-1a` e `us-east-1b`)
- CIDRs: `10.0.3.0/24` e `10.0.4.0/24`
- Sem rota para o Internet Gateway — sem acesso direto à internet
- Hospedam o RDS PostgreSQL (o DB Subnet Group exige mínimo 2 AZs)

### 4. Internet Gateway
- Criar um Internet Gateway e associá-lo à VPC
- Permite que instâncias nas subnets públicas se comuniquem com a internet

### 5. Route Table pública
- Criar uma Route Table com rota `0.0.0.0/0 → Internet Gateway`
- Associar as 2 subnets públicas a essa Route Table
- As subnets privadas não devem ter essa rota

### 6. Security Group da EC2 (sg-app)
- Permitir entrada na porta **80** (HTTP) de qualquer origem (`0.0.0.0/0`)
- Permitir entrada na porta **22** (SSH) somente do CIDR configurado via variável `ssh_allowed_cidr`
- Permitir saída irrestrita (`0.0.0.0/0`) para instalação de pacotes e imagens Docker

### 7. Security Group do RDS (sg-db)
- Permitir entrada na porta **5432** (PostgreSQL) somente com origem no `sg-app`
- Bloquear qualquer outra origem — o banco nunca deve ser acessível pela internet
- Permitir saída irrestrita

### 8. Restrições do AWS Learn Lab
- Não criar recursos `aws_iam_role`, `aws_iam_user` ou `aws_iam_instance_profile`
- Não usar Route 53, ACM ou CloudFront
- Usar somente a região `us-east-1`

### 9. Outputs esperados

| Output | Descrição |
|---|---|
| `vpc_id` | ID da VPC criada |
| `public_subnet_ids` | Lista com os IDs das subnets públicas |
| `private_subnet_ids` | Lista com os IDs das subnets privadas |
| `sg_app_id` | ID do Security Group da EC2 |
| `sg_db_id` | ID do Security Group do RDS |
