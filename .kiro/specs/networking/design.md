# Design — Módulo networking

## Decisões de Arquitetura

### Bloco CIDR da VPC
- Escolhido `10.0.0.0/16` por ser um bloco privado padrão (RFC 1918)
- Oferece 65.536 endereços, suficiente para crescimento futuro
- Subnets usam `/24` (256 endereços cada), deixando espaço para novas subnets

### Separação pública/privada
- EC2 fica em subnet **pública** porque precisa receber tráfego HTTP da internet e ser acessível via SSH
- RDS fica em subnet **privada** porque não deve ser acessível diretamente da internet — apenas pela EC2

### Por que 2 AZs nas subnets privadas?
O recurso `aws_db_subnet_group` do RDS exige obrigatoriamente subnets em pelo menos 2 Availability Zones. Sem isso, o `terraform apply` falha com erro de validação da AWS.

### Security Groups com menor privilégio
- `sg-db` aceita conexões na porta 5432 somente com origem no `sg-app` (referência por ID, não por CIDR)
- Isso garante que apenas a EC2 consiga conectar ao banco
- `ssh_allowed_cidr` deve ser configurado com o IP do operador (`x.x.x.x/32`)

### Uso de `count` para subnets
- As subnets são criadas com `count = length(var.public_subnet_cidrs)`
- Evita duplicação de código e permite adicionar subnets apenas alterando variáveis

### Sem NAT Gateway
- As subnets privadas não têm NAT Gateway por restrição de custo do AWS Learn Lab
- O RDS não precisa de acesso à internet para funcionar

## Estrutura dos arquivos

```
modules/networking/
├── main.tf       ← VPC, subnets, IGW, route tables, security groups
├── variables.tf  ← vpc_cidr, subnet CIDRs, AZs, ssh_allowed_cidr
└── outputs.tf    ← vpc_id, public_subnet_ids, private_subnet_ids, sg_app_id, sg_db_id
```

## Dependências
- Não depende de outros módulos — é o primeiro a ser criado
- Os módulos `compute` e `database` dependem dos outputs deste módulo
