# TODO: Ajuste a AMI ou o tipo de instância se necessário

# -----------------------------------------------------------------------------
# Busca a AMI mais recente do Amazon Linux 2023 na região configurada
# -----------------------------------------------------------------------------
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -----------------------------------------------------------------------------
# Referencia o LabInstanceProfile existente no AWS Learn Lab
# NÃO cria IAM role — o Learn Lab não permite
# -----------------------------------------------------------------------------
data "aws_iam_instance_profile" "lab" {
  name = "LabInstanceProfile"
}

# -----------------------------------------------------------------------------
# Key pair para acesso SSH à instância
# -----------------------------------------------------------------------------
resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = var.ec2_public_key

  tags = {
    Name    = "${var.project_name}-key"
    Project = var.project_name
  }
}

# -----------------------------------------------------------------------------
# Instância EC2 — sobe o Moodle automaticamente via user_data.sh no boot
# -----------------------------------------------------------------------------
resource "aws_instance" "moodle" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.ec2_instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.sg_app_id]
  key_name               = aws_key_pair.main.key_name
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/user_data.sh", {
    rds_host    = var.rds_address
    rds_port    = var.rds_port
    db_name     = var.db_name
    db_username = var.db_username
    db_password = var.db_password
  })

  tags = {
    Name    = "${var.project_name}-ec2"
    Project = var.project_name
  }
}
