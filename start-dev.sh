#!/bin/bash

# Script para iniciar o ambiente de desenvolvimento Artrivium
# Garante que o script pare se algum comando falhar
set -e

echo "=== Iniciando Ambiente de Desenvolvimento Artrivium ==="

# 1. Iniciar os containers Docker (Postgres) em background
echo "[1/6] Subindo containers Docker (PostgreSQL)..."
docker-compose -f Docker/docker-compose.yaml up -d
echo "Containers Docker iniciados."

# 2. Aguardar o PostgreSQL ficar pronto
echo "[2/6] Aguardando PostgreSQL ficar pronto..."
# Tenta conectar usando pg_isready dentro do container. Ajuste os parâmetros se necessário.
# (-h localhost porque estamos executando DENTRO do container postgres)
# (-T desabilita pseudo-tty, melhor para scripts)
# (-q modo quieto, só retorna status)
until docker-compose -f Docker/docker-compose.yaml exec -T postgres pg_isready -h localhost -p 5432 -U admin -d atrivium-database -q; do
  echo "PostgreSQL indisponível - aguardando 2 segundos..."
  sleep 2
done
echo "PostgreSQL está pronto."

# 3. Executar o script SQL inicial (se existir e não vazio)
INIT_SQL_FILE="DataBase/SQL/init.sql"
if [ -s "$INIT_SQL_FILE" ]; then
  echo "[3/6] Executando script SQL inicial ($INIT_SQL_FILE)..."
  # Define a senha temporariamente para o comando psql
  export PGPASSWORD='devpassword' # Senha definida no docker-compose.yaml
  cat "$INIT_SQL_FILE" | docker-compose -f Docker/docker-compose.yaml exec -T postgres psql -h localhost -p 5432 -U admin -d atrivium-database #
  # Remove a variável de ambiente da senha
  unset PGPASSWORD
  echo "Script SQL executado."
else
    echo "[3/6] Nenhum script SQL inicial encontrado ou está vazio ($INIT_SQL_FILE). Pulando."
fi

# 4. Instalar dependências e iniciar o Backend
echo "[4/6] Configurando e iniciando o Backend..."
cd BackEnd
echo "Instalando dependências do backend..."
npm install
echo "Iniciando servidor backend (nodemon)..."
# Inicia em background (&) para que o script possa continuar
npm run dev &
cd ..
echo "Backend iniciado em background."

# 5. Instalar dependências e iniciar o Frontend
echo "[5/6] Configurando e iniciando o Frontend..."
cd FrontEnd
echo "Instalando dependências do frontend..."
npm install
echo "[6/6] Iniciando servidor frontend (Vite)... (Pressione Ctrl+C aqui para parar o frontend)"
# Inicia em foreground - o script vai 'parar' aqui até você cancelar (Ctrl+C)
npm run dev

echo "=== Ambiente de Desenvolvimento Finalizado ==="
# Nota: O backend continua rodando em background. Use 'docker-compose down' para parar tudo.