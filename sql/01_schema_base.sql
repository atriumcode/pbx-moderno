-- PBX Moderno - Schema Base
-- PARTE 1/6
-- Criação de tipos, tenants, usuários, extensões, troncos, rotas e URA

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

--------------------------------------------------------
-- TABELA DE TENANTS (multiclientes)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS tenants (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nome         TEXT NOT NULL,
    slug         TEXT NOT NULL UNIQUE,
    dominio      TEXT,
    ativo        BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

--------------------------------------------------------
-- ENUM: Tipo de usuário (ACL)
--------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
        CREATE TYPE user_role AS ENUM ('admin', 'suporte', 'cliente');
    END IF;
END$$;

--------------------------------------------------------
-- TABELA DE USUÁRIOS DO SISTEMA
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS app_users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id       UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome            TEXT NOT NULL,
    email           TEXT NOT NULL UNIQUE,
    senha_hash      TEXT NOT NULL,
    role            user_role NOT NULL DEFAULT 'admin',
    ativo           BOOLEAN NOT NULL DEFAULT TRUE,
    ultimo_login    TIMESTAMPTZ,
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em   TIMESTAMPTZ
);

--------------------------------------------------------
-- ENUM: Tipos de Ramal
--------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'ramal_tipo') THEN
        CREATE TYPE ramal_tipo AS ENUM ('interno', 'fila', 'ura', 'tronco_logico');
    END IF;
END$$;

--------------------------------------------------------
-- TABELA DE EXTENSÕES DO PBX (ramais)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_extensions (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id         UUID REFERENCES tenants(id) ON DELETE CASCADE,
    numero            VARCHAR(10) NOT NULL,
    nome_exibicao     TEXT NOT NULL,
    tipo              ramal_tipo NOT NULL DEFAULT 'interno',
    pjsip_endpoint_id VARCHAR(40),
    gravar_chamadas   BOOLEAN NOT NULL DEFAULT TRUE,
    ativo             BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, numero)
);

CREATE INDEX IF NOT EXISTS idx_extensions_tenant_numero
    ON pbx_extensions (tenant_id, numero);
--------------------------------------------------------
-- ENUM: Tipo de Tronco
--------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'tronco_tipo') THEN
        CREATE TYPE tronco_tipo AS ENUM ('pjsip', 'analógico', 'digital');
    END IF;
END$$;

--------------------------------------------------------
-- TABELA DE TRONCOS (Trunks)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_trunks (
    id                 UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id          UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome               TEXT NOT NULL,
    tipo               tronco_tipo NOT NULL DEFAULT 'pjsip',
    pjsip_endpoint_id  VARCHAR(40),
    callerid_out       TEXT,
    permitir_saida     BOOLEAN NOT NULL DEFAULT TRUE,
    ativo              BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

--------------------------------------------------------
-- ENUM: Tipo de destino nas rotas
--------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'rota_destino_tipo') THEN
        CREATE TYPE rota_destino_tipo AS ENUM (
            'EXTENSAO',
            'FILA',
            'URA',
            'VOICEMAIL',
            'HANGUP'
        );
    END IF;
END$$;

--------------------------------------------------------
-- TABELA DE ROTAS DE ENTRADA (Inbound)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_inbound_routes (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id        UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome             TEXT NOT NULL,
    did_pattern      VARCHAR(64) NOT NULL,
    cid_pattern      VARCHAR(64),
    prioridade       INTEGER NOT NULL DEFAULT 1,
    destino_tipo     rota_destino_tipo NOT NULL,
    destino_ref      UUID,
    ativo            BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_inbound_routes_tenant_did
    ON pbx_inbound_routes (tenant_id, did_pattern);

--------------------------------------------------------
-- TABELA DE ROTAS DE SAÍDA (Outbound)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_outbound_routes (
    id                 UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id          UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome               TEXT NOT NULL,
    padrao_discagem    VARCHAR(64) NOT NULL,
    prefixo_remover    SMALLINT NOT NULL DEFAULT 0,
    prefixo_adicionar  VARCHAR(16),
    tronco_id          UUID REFERENCES pbx_trunks(id) ON DELETE RESTRICT,
    prioridade         INTEGER NOT NULL DEFAULT 1,
    permitido_para_role user_role[] DEFAULT ARRAY['admin','suporte']::user_role[],
    ativo              BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_outbound_routes_tenant
    ON pbx_outbound_routes (tenant_id, prioridade);
--------------------------------------------------------
-- TABELA DE URA (IVR)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_ivrs (
    id                 UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id          UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome               TEXT NOT NULL,
    descricao          TEXT,
    arquivo_audio      TEXT NOT NULL,
    timeout_seg        INTEGER NOT NULL DEFAULT 5,
    tentativas_max     INTEGER NOT NULL DEFAULT 3,
    destino_falha_tipo rota_destino_tipo,
    destino_falha_ref  UUID,
    criado_em          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

--------------------------------------------------------
-- TABELA DE OPÇÕES DO IVR
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_ivr_options (
    id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    ivr_id         UUID NOT NULL REFERENCES pbx_ivrs(id) ON DELETE CASCADE,
    digito         VARCHAR(4) NOT NULL,
    destino_tipo   rota_destino_tipo NOT NULL,
    destino_ref    UUID,
    UNIQUE (ivr_id, digito)
);
--------------------------------------------------------
-- TABELA DE FILAS (Queues)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_queues (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id         UUID REFERENCES tenants(id) ON DELETE CASCADE,
    nome              TEXT NOT NULL,
    queue_asterisk    VARCHAR(128) NOT NULL,
    estrategia        TEXT NOT NULL DEFAULT 'ringall',
    timeout_seg       INTEGER NOT NULL DEFAULT 30,
    wrapup_seg        INTEGER NOT NULL DEFAULT 5,
    max_chamadas      INTEGER NOT NULL DEFAULT 0,
    gravar_chamadas   BOOLEAN NOT NULL DEFAULT TRUE,
    ativo             BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, queue_asterisk)
);

CREATE INDEX IF NOT EXISTS idx_queues_tenant
    ON pbx_queues (tenant_id);

--------------------------------------------------------
-- TABELA DE MEMBROS DE FILA (Queue Members)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_queue_members (
    id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    queue_id       UUID NOT NULL REFERENCES pbx_queues(id) ON DELETE CASCADE,
    extension_id   UUID NOT NULL REFERENCES pbx_extensions(id) ON DELETE CASCADE,
    penalty        INTEGER NOT NULL DEFAULT 0,
    pausado        BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (queue_id, extension_id)
);

--------------------------------------------------------
-- TABELA DE AGENTES (Lógicos, independem de ramal)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_agents (
    id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id      UUID REFERENCES tenants(id) ON DELETE CASCADE,
    user_id        UUID REFERENCES app_users(id) ON DELETE SET NULL,
    extension_id   UUID REFERENCES pbx_extensions(id) ON DELETE SET NULL,
    codigo_agente  VARCHAR(32) NOT NULL,
    pin_login      VARCHAR(32),
    ativo          BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (tenant_id, codigo_agente)
);
--------------------------------------------------------
-- ENUM: Direção das chamadas
--------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'call_direction') THEN
        CREATE TYPE call_direction AS ENUM ('entrada', 'saida', 'interna');
    END IF;
END$$;

--------------------------------------------------------
-- TABELA DE GRAVAÇÕES (Recordings)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_recordings (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id       UUID REFERENCES tenants(id) ON DELETE CASCADE,
    uniqueid        VARCHAR(150),
    direction       call_direction,
    ramal_origem    VARCHAR(80),
    ramal_destino   VARCHAR(80),
    queue_asterisk  VARCHAR(128),
    agente_codigo   VARCHAR(32),
    caminho_arquivo TEXT NOT NULL,
    duracao_seg     INTEGER,
    criado_em       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_recordings_tenant_data
    ON pbx_recordings (tenant_id, criado_em);

--------------------------------------------------------
-- TABELA DE DISPOSITIVOS WEBRTC
-- (controle de terminais SIP registrados via browser)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS pbx_webrtc_devices (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id           UUID REFERENCES app_users(id) ON DELETE CASCADE,
    extension_id      UUID REFERENCES pbx_extensions(id) ON DELETE SET NULL,
    descricao         TEXT,
    navegador_ua      TEXT,
    ultimo_ip         INET,
    ultimo_registro   TIMESTAMPTZ,
    ativo             BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
--------------------------------------------------------
-- ÍNDICES E OTIMIZAÇÕES FINAIS
--------------------------------------------------------

-- Otimiza consulta por tenant + datas
CREATE INDEX IF NOT EXISTS idx_tenants_ativos
    ON tenants (ativo);

CREATE INDEX IF NOT EXISTS idx_app_users_tenant
    ON app_users (tenant_id);

CREATE INDEX IF NOT EXISTS idx_extensions_tenant
    ON pbx_extensions (tenant_id);

CREATE INDEX IF NOT EXISTS idx_trunks_tenant
    ON pbx_trunks (tenant_id);

CREATE INDEX IF NOT EXISTS idx_agents_tenant
    ON pbx_agents (tenant_id);

CREATE INDEX IF NOT EXISTS idx_ivrs_tenant
    ON pbx_ivrs (tenant_id);

CREATE INDEX IF NOT EXISTS idx_queues_tenant_created
    ON pbx_queues (tenant_id, criado_em);

-- Relacionamentos de alto uso
CREATE INDEX IF NOT EXISTS idx_queue_members_queue
    ON pbx_queue_members (queue_id);

CREATE INDEX IF NOT EXISTS idx_webrtc_devices_user
    ON pbx_webrtc_devices (user_id);

--------------------------------------------------------
-- SCHEMA BASE FINALIZADO
--------------------------------------------------------

-- Indica sucesso ao instalador
SELECT 'PBX_SCHEMA_BASE_OK' AS status;

