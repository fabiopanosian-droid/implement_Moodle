#!/bin/bash
# TODO: Ajuste as versões do Docker Compose ou o caminho de instalação se necessário
set -euo pipefail

# -----------------------------------------------------------------------------
# 1. Instala o Docker Engine via dnf (Amazon Linux 2023)
# -----------------------------------------------------------------------------
dnf install -y docker

# -----------------------------------------------------------------------------
# 2. Habilita e inicia o serviço Docker
# -----------------------------------------------------------------------------
systemctl enable --now docker

# -----------------------------------------------------------------------------
# 3. Instala o Docker Compose v2 como plugin Docker
# -----------------------------------------------------------------------------
mkdir -p /usr/local/lib/docker/cli-plugins
curl -SL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# -----------------------------------------------------------------------------
# 4. Cria o diretório de trabalho do Moodle
# -----------------------------------------------------------------------------
mkdir -p /opt/moodle

# -----------------------------------------------------------------------------
# 5. Cria o docker-compose.yml no servidor
# -----------------------------------------------------------------------------
cat > /opt/moodle/docker-compose.yml << 'EOF'
services:
  db:
    image: postgres:15
    restart: unless-stopped
    env_file:
      - .env
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}"]
      interval: 30s
      timeout: 10s
      retries: 5
      start_period: 30s
    volumes:
      - db_data:/var/lib/postgresql/data

  moodle:
    image: bitnami/moodle:latest
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "80:8080"
    env_file:
      - .env
    volumes:
      - moodle_data:/bitnami/moodle
      - moodle_www:/bitnami/moodledata

volumes:
  db_data:
  moodle_data:
  moodle_www:
EOF

# -----------------------------------------------------------------------------
# 6. Cria o .env com as variáveis do RDS injetadas pelo Terraform templatefile
# -----------------------------------------------------------------------------
cat > /opt/moodle/.env << EOF
POSTGRES_DB=${db_name}
POSTGRES_USER=${db_username}
POSTGRES_PASSWORD=${db_password}
MOODLE_DATABASE_TYPE=pgsql
MOODLE_DATABASE_HOST=${rds_host}
MOODLE_DATABASE_PORT_NUMBER=${rds_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD=${db_password}
MOODLE_USERNAME=admin
MOODLE_PASSWORD=Admin1234!
MOODLE_SITE_NAME=Moodle Challenge
EOF

# -----------------------------------------------------------------------------
# 7. Sobe o Moodle com Docker Compose
# -----------------------------------------------------------------------------
docker compose -f /opt/moodle/docker-compose.yml up -d
