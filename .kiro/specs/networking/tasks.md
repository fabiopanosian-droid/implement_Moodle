# Tasks — Módulo networking

## Lista de Tarefas

- [x] Criar a estrutura de diretórios `terraform/modules/networking/`
- [x] Criar `variables.tf` com todas as variáveis do módulo
- [x] Criar `main.tf` com a VPC e DNS hostnames habilitado
- [x] Criar subnets públicas com `map_public_ip_on_launch = true`
- [x] Criar subnets privadas sem rota para internet
- [x] Criar Internet Gateway associado à VPC
- [x] Criar Route Table pública com rota `0.0.0.0/0 → IGW`
- [x] Associar subnets públicas à Route Table
- [x] Criar Security Group `sg-app` com ingress HTTP (80) e SSH (22 restrito)
- [x] Criar Security Group `sg-db` com ingress PostgreSQL (5432) somente do `sg-app`
- [x] Criar `outputs.tf` exportando todos os IDs necessários
- [x] Validar com `terraform validate` sem erros
- [ ] Executar `terraform plan` com credenciais reais do AWS Academy e tirar screenshot
- [ ] Confirmar no console AWS que VPC, subnets e security groups foram criados
