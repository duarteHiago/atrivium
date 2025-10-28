-- Active: 1761325149874@@127.0.0.1@5433@atrivium-database
-- Criação da tabela de usuários (users)

CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; 

CREATE TABLE IF NOT EXISTS users (
    user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL, 
    birth_date DATE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL, 
    cep VARCHAR(9), 
    address TEXT,
    gender VARCHAR(10), 
    
    -- === LINHA ADICIONADA ===
    role VARCHAR(20) NOT NULL DEFAULT 'user', -- Papel do usuário ('user', 'admin')
    -- === FIM DA ADIÇÃO ===

    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP 
);

-- (Opcional) Trigger para atualizar 'updated_at' automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Garante que o trigger só é criado se a tabela existir (caso já tenha sido criada antes)
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'users') THEN
        -- Remove o trigger antigo se existir, para evitar duplicação
        DROP TRIGGER IF EXISTS update_user_updated_at ON users; 
        
        -- Cria o trigger
        CREATE TRIGGER update_user_updated_at BEFORE UPDATE
            ON users FOR EACH ROW EXECUTE FUNCTION
            update_updated_at_column();
    END IF;
END $$;


-- Adicionar índices para otimizar buscas por email e cpf
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_cpf ON users(cpf);