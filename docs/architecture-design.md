# Design de Arquitetura — Moodle Docker AWS Challenge

---

## Visão Geral

Esta solução provisiona o Moodle 4.x em ambiente de nuvem AWS usando infraestrutura como código com Terraform. Os recursos criados são: uma VPC com subnets públicas e privadas, uma instância EC2 que executa o Moodle via Docker, e um banco de dados RDS PostgreSQL 15 isolado em subnet privada.

O Moodle é executado na EC2 através de um script `user_data.sh` que roda automaticamente no primeiro boot da instância. Esse script instala o Docker Engine, o Docker Compose v2 e sobe os contêineres do Moodle apontando para o banco RDS como backend de dados.

A separação entre EC2 (subnet pública) e RDS (subnet privada) garante que o banco de dados nunca seja acessível diretamente pela internet. O acesso ao banco ocorre somente pela EC2, controlado por Security Groups com regras de menor privilégio.

Toda a infraestrutura foi construída respeitando as restrições do AWS Academy Learner Lab: sem criação de IAM roles, sem Route 53, ACM ou CloudFront, usando o `LabInstanceProfile` existente e a região `us-east-1`.

---

## Diagrama de Arquitetura

```
                        INTERNET
                            |
                            ▼
                   [Internet Gateway]
                            |
              VPC: 10.0.0.0/16 (us-east-1)
              ┌─────────────────────────────────────────┐
              │                                         │
              │  Subnet Pública us-east-1a              │
              │  10.0.1.0/24                            │
              │  ┌──────────────────────────────────┐   │
              │  │  EC2 (t3.micro)                  │   │
              │  │  Amazon Linux 2023               │   │
              │  │  SG-APP: porta 80 (HTTP)         │   │
              │  │          porta 22 (SSH)          │   │
              │  │  Docker → Moodle 4.x             │   │
              │  └──────────────┬───────────────────┘   │
              │                 │ porta 5432             │
              │  ───────────────────────────────────     │
              │                 │                        │
              │  Subnet Privada us-east-1a               │
              │  10.0.3.0/24                            │
              │  ┌──────────────────────────────────┐   │
              │  │  RDS PostgreSQL 15               │   │
              │  │  db.t3.micro — 20 GB gp2         │   │
              │  │  SG-DB: porta 5432               │   │
              │  │  origem: somente SG-APP          │   │
              │  │  publicly_accessible = false     │   │
              │  └──────────────────────────────────┘   │
              │                                         │
              │  Subnet Privada us-east-1b               │
              │  10.0.4.0/24                            │
              │  (reservada para o DB Subnet Group)     │
              │                                         │
              └─────────────────────────────────────────┘

Fluxo: Usuário → Internet → IGW → Route Table Pública → EC2 (porta 80)
                                                       → RDS (porta 5432, interno)
```

---

## Decisões de Design

| Componente | Escolha | Justificativa |
|---|---|---|
| Tipo de instância EC2 | `t3.medium` | Recursos suficientes para executar o Moodle em ambiente de estudo; custo mínimo compatível com o crédito do AWS Learn Lab |
| Engine do banco de dados | RDS PostgreSQL 15 | Mesma versão usada no ambiente Docker local, garantindo paridade entre desenvolvimento e produção |
| Classe da instância RDS | `db.t3.micro` | Custo mínimo disponível no Learn Lab; suficiente para carga de estudo e testes |
| AMI da EC2 | Amazon Linux 2023 | AMI oficial e atualizada da AWS; suporte nativo ao Docker via gerenciador de pacotes `dnf` |
| Topologia de rede | 1 subnet pública + 2 privadas | EC2 precisa de acesso público para HTTP/SSH; RDS deve ficar em subnet privada por segurança; 2 AZs são obrigatórias para o DB Subnet Group do RDS |
| Acesso IAM na EC2 | `LabInstanceProfile` via data source | O AWS Learn Lab não permite criar IAM roles ou instance profiles; o `LabInstanceProfile` já existe na conta e é referenciado via `data source` |

---

## Componentes

### VPC

- **Nome:** `moodle-challenge-vpc`
- **CIDR:** `10.0.0.0/16`
- **Região:** `us-east-1`
- **DNS hostnames:** habilitado (`enable_dns_hostnames = true`)
- **Função:** isola toda a infraestrutura do Moodle em uma rede virtual privada, controlando o tráfego de entrada e saída através de Security Groups e Route Tables

### Subnets

| Nome | Tipo | CIDR | AZ | Recurso hospedado |
|---|---|---|---|---|
| `moodle-challenge-public-1` | Pública | `10.0.1.0/24` | `us-east-1a` | EC2 (Moodle) |
| `moodle-challenge-public-2` | Pública | `10.0.2.0/24` | `us-east-1b` | Reserva / alta disponibilidade |
| `moodle-challenge-private-1` | Privada | `10.0.3.0/24` | `us-east-1a` | RDS PostgreSQL |
| `moodle-challenge-private-2` | Privada | `10.0.4.0/24` | `us-east-1b` | DB Subnet Group (obrigatório 2 AZs) |

### Internet Gateway e Route Table

- **Internet Gateway:** `moodle-challenge-igw` — conectado à VPC, permite que instâncias nas subnets públicas se comuniquem com a internet
- **Route Table pública:** `moodle-challenge-rt-public` — contém a rota `0.0.0.0/0 → IGW`, associada às subnets públicas
- As subnets privadas **não têm rota para o IGW**, impedindo acesso direto à internet

### Security Group — EC2

- **Nome:** `moodle-challenge-sg-app`
- **Ingresso:**
  - Porta 80 (HTTP) — origem `0.0.0.0/0` (acesso público ao Moodle)
  - Porta 22 (SSH) — origem restrita ao CIDR do operador (`ssh_allowed_cidr`)
- **Egresso:** irrestrito (`0.0.0.0/0`) — permite que a EC2 acesse a internet para instalar pacotes e baixar imagens Docker

### Security Group — RDS

- **Nome:** `moodle-challenge-sg-db`
- **Ingresso:**
  - Porta 5432 (PostgreSQL) — origem **somente o `sg-app`** (security group da EC2)
  - Nenhuma outra origem permitida — o banco nunca é acessível diretamente pela internet
- **Egresso:** irrestrito

### Instância EC2

- **Tipo:** `t3.micro`
- **AMI:** Amazon Linux 2023 (buscada via `data "aws_ami"` com filtro `al2023-ami-*-x86_64`)
- **Subnet:** `moodle-challenge-public-1` (`us-east-1a`)
- **IAM Instance Profile:** `LabInstanceProfile` (referenciado via data source, não criado)
- **Key pair:** criado a partir da chave pública fornecida via variável `ec2_public_key`
- **user_data.sh:** executado no primeiro boot — instala Docker Engine via `dnf`, instala Docker Compose v2, cria `/opt/moodle/` com `docker-compose.yml` e `.env`, e executa `docker compose up -d`

### RDS PostgreSQL

- **Identificador:** `moodle-challenge-db`
- **Engine:** PostgreSQL 15
- **Classe:** `db.t3.micro`
- **Armazenamento:** 20 GB gp2
- **Multi-AZ:** não (ambiente de estudo)
- **`publicly_accessible`:** `false` — acesso somente pela EC2 na mesma VPC
- **`skip_final_snapshot`:** `true` — permite `terraform destroy` sem travar
- **DB Subnet Group:** agrupa as subnets privadas `us-east-1a` e `us-east-1b`

---

## Segurança

**Isolamento de rede:** o RDS está em subnets privadas sem rota para o Internet Gateway. Mesmo que um atacante descubra o endpoint do banco, não consegue conectar porque não há caminho de rede da internet até ele.

**Menor privilégio nos Security Groups:** o `sg-db` aceita conexões na porta 5432 somente com origem no `sg-app`. Isso significa que apenas a própria EC2 pode conectar ao banco — nenhum outro recurso, nem mesmo outras instâncias na mesma VPC.

**Gerenciamento de credenciais:** as senhas do banco são passadas via variáveis Terraform marcadas com `sensitive = true`. Elas nunca aparecem em texto simples nos arquivos `.tf` commitados. O arquivo `terraform.tfvars` com os valores reais está no `.gitignore`.

**Acesso SSH restrito:** a variável `ssh_allowed_cidr` deve ser configurada com o IP do operador (formato `x.x.x.x/32`), evitando expor a porta 22 para a internet inteira.

**IAM sem criação de roles:** o `LabInstanceProfile` é referenciado via `data source`, respeitando a restrição do AWS Learn Lab que proíbe a criação de IAM roles e instance profiles.

---

## Escalabilidade

**Limitações atuais do ambiente Learn Lab:**
- EC2 em AZ única (sem Auto Scaling Group)
- RDS sem Multi-AZ (failover automático desabilitado)
- Instâncias `t3.micro` com capacidade limitada de CPU e memória
- Sem Load Balancer (acesso direto pelo DNS público da EC2)

**Como escalar em produção:**
- Substituir a EC2 única por um **Auto Scaling Group** com Launch Template, garantindo alta disponibilidade e escalabilidade horizontal
- Habilitar **Multi-AZ no RDS** para failover automático em caso de falha
- Adicionar um **Application Load Balancer** na frente das instâncias EC2
- Usar **ElastiCache** para cache de sessões do Moodle, reduzindo carga no banco
- Configurar **CloudFront** para distribuir conteúdo estático com baixa latência

**Mudanças no Terraform para escalar:**
- Substituir `aws_instance` por `aws_autoscaling_group` + `aws_launch_template`
- Adicionar `aws_lb` e `aws_lb_target_group`
- Habilitar `multi_az = true` no `aws_db_instance`
- Aumentar `allocated_storage` e trocar para `storage_type = "gp3"`

---

## Custo Estimado

| Serviço | Tipo/Configuração | Custo estimado (USD/mês) |
|---|---|---|
| EC2 | `t3.micro`, On-Demand, 730h | ~$8,47 |
| RDS PostgreSQL | `db.t3.micro`, 20 GB gp2, 730h | ~$25,92 |
| Armazenamento EBS (EC2) | 8 GB gp3 | ~$0,64 |
| Transferência de dados | ~1 GB saída | ~$0,09 |
| **Total estimado** | | **~$56,93** |

> Referência: [AWS Pricing Calculator](https://calculator.aws/) — valores aproximados para `us-east-1`, On-Demand, sem desconto.
