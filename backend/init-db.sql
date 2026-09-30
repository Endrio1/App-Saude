-- Inicialização de extensões do PostgreSQL para consultas geoespaciais
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

-- Tabela principal de unidades de saúde (estrutura base)
CREATE TABLE IF NOT EXISTS unidades_saude (
    id BIGSERIAL PRIMARY KEY,
    cnes VARCHAR(7) UNIQUE,
    nome VARCHAR(255) NOT NULL,
    tipo VARCHAR(50),
    endereco TEXT,
    bairro VARCHAR(150),
    cep VARCHAR(9),
    -- Campos estendidos para funcionalidades do app
    telefone VARCHAR(30),
    horario_funcionamento TEXT,
    is_24h BOOLEAN DEFAULT false,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION
);

CREATE INDEX IF NOT EXISTS idx_unidades_saude_nome
    ON unidades_saude (nome);

CREATE INDEX IF NOT EXISTS idx_unidades_saude_bairro
    ON unidades_saude (bairro);

CREATE INDEX IF NOT EXISTS idx_unidades_saude_tipo
    ON unidades_saude (tipo);

CREATE INDEX IF NOT EXISTS idx_unidades_saude_coords
    ON unidades_saude (latitude, longitude);
