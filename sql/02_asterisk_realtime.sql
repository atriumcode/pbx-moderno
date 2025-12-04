-- PBX Moderno - Asterisk Realtime Schema
-- PARTE 1/6
-- pjsip: endpoints, auths, aors

--------------------------------------------------------
-- TABELA PS_AORS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_aors (
    id                      VARCHAR(40) PRIMARY KEY,
    contact                 VARCHAR(255),
    default_expiration      INTEGER,
    max_contacts            INTEGER,
    minimum_expiration      INTEGER,
    maximum_expiration      INTEGER,
    remove_existing         VARCHAR(10),
    qualify_frequency       INTEGER,
    qualify_timeout         DOUBLE PRECISION,
    authenticate_qualify    VARCHAR(10),
    outbound_proxy          VARCHAR(40),
    support_path            VARCHAR(10),
    mailboxes               VARCHAR(80),
    voicemail_extension     VARCHAR(40)
);

CREATE INDEX IF NOT EXISTS idx_ps_aors_contact
    ON ps_aors (contact);


--------------------------------------------------------
-- TABELA PS_AUTHS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_auths (
    id             VARCHAR(40) PRIMARY KEY,
    auth_type      VARCHAR(20),
    nonce_lifetime INTEGER,
    md5_cred       VARCHAR(40),
    password       VARCHAR(255),
    realm          VARCHAR(40),
    username       VARCHAR(80)
);


--------------------------------------------------------
-- TABELA PS_ENDPOINTS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_endpoints (
    id                                VARCHAR(40) PRIMARY KEY,
    transport                         VARCHAR(40),
    aors                              VARCHAR(200),
    auth                              VARCHAR(40),
    context                           VARCHAR(40),
    disallow                          VARCHAR(200),
    allow                             VARCHAR(200),
    direct_media                      VARCHAR(10),
    connected_line_method             VARCHAR(20),
    direct_media_method               VARCHAR(20),
    direct_media_glare_mitigation     VARCHAR(20),
    disable_direct_media_on_nat       VARCHAR(10),
    dtmf_mode                         VARCHAR(20),
    external_media_address            VARCHAR(40),
    force_rport                       VARCHAR(10),
    ice_support                       VARCHAR(10),
    identify_by                       VARCHAR(40),
    mailboxes                         VARCHAR(40),
    moh_suggest                       VARCHAR(40),
    outbound_auth                     VARCHAR(40),
    outbound_proxy                    VARCHAR(40),
    rewrite_contact                   VARCHAR(10),
    rtp_ipv6                          VARCHAR(10),
    rtp_symmetric                     VARCHAR(10),
    send_diversion                    VARCHAR(10),
    send_pai                          VARCHAR(10),
    send_rpid                         VARCHAR(10),
    timers_min_se                     INTEGER,
    timers                            VARCHAR(20),
    timers_sess_expires               INTEGER,
    callerid                          VARCHAR(80),
    callerid_privacy                  VARCHAR(40),
    callerid_tag                      VARCHAR(40),
    "100rel"                          VARCHAR(20),
    aggregate_mwi                     VARCHAR(10),
    trust_id_inbound                  VARCHAR(10),
    trust_id_outbound                 VARCHAR(10),
    use_ptime                         VARCHAR(10),
    use_avpf                          VARCHAR(10),
    media_encryption                  VARCHAR(20),
    inband_progress                   VARCHAR(10),
    call_group                        VARCHAR(40),
    pickup_group                      VARCHAR(40),
    named_call_group                  VARCHAR(40),
    named_pickup_group                VARCHAR(40),
    device_state_busy_at              INTEGER,
    fax_detect                        VARCHAR(10),
    t38_udptl                         VARCHAR(10),
    t38_udptl_ec                      VARCHAR(20),
    t38_udptl_maxdatagram             INTEGER,
    t38_udptl_nat                     VARCHAR(10),
    t38_udptl_ipv6                    VARCHAR(10),
    tone_zone                         VARCHAR(40),
    language                          VARCHAR(40),
    one_touch_recording               VARCHAR(10),
    record_on_feature                 VARCHAR(40),
    record_off_feature                VARCHAR(40),
    rtp_engine                        VARCHAR(40),
    allow_transfer                    VARCHAR(10),
    allow_subscribe                   VARCHAR(10),
    sdp_owner                         VARCHAR(40),
    sdp_session                       VARCHAR(40),
    tos_audio                         VARCHAR(10),
    tos_video                         VARCHAR(10),
    sub_min_expiry                    INTEGER,
    from_domain                       VARCHAR(40),
    from_user                         VARCHAR(40),
    mwi_from_user                     VARCHAR(40),
    dtls_verify                       VARCHAR(40),
    dtls_rekey                        VARCHAR(40),
    dtls_cert_file                    VARCHAR(200),
    dtls_private_key                  VARCHAR(200),
    dtls_cipher                       VARCHAR(200),
    dtls_ca_file                      VARCHAR(200),
    dtls_ca_path                      VARCHAR(200),
    dtls_setup                        VARCHAR(20),
    srtp_tag_32                       VARCHAR(10),
    media_address                     VARCHAR(40),
    redirect_method                   VARCHAR(20),
    set_var                           TEXT,
    cos_audio                         INTEGER,
    cos_video                         INTEGER,
    message_context                   VARCHAR(40),
    force_avp                         VARCHAR(10),
    media_use_received_transport      VARCHAR(10),
    accountcode                       VARCHAR(80),
    user_eq_phone                     VARCHAR(10),
    moh_passthrough                   VARCHAR(10),
    media_encryption_optimistic       VARCHAR(10),
    rpid_immediate                    VARCHAR(10),
    g726_non_standard                 VARCHAR(10),
    rtp_keepalive                     INTEGER,
    rtp_timeout                       INTEGER,
    rtp_timeout_hold                  INTEGER,
    bind_rtp_to_media_address         VARCHAR(10),
    voicemail_extension               VARCHAR(40),
    mwi_subscribe_replaces_unsolicited INTEGER,
    deny                              VARCHAR(95),
    permit                            VARCHAR(95),
    acl                               VARCHAR(40),
    contact_deny                      VARCHAR(95),
    contact_permit                    VARCHAR(95),
    contact_acl                       VARCHAR(40),
    subscribe_context                 VARCHAR(40),
    fax_detect_timeout                INTEGER,
    contact_user                      VARCHAR(80),
    asymmetric_rtp_codec              VARCHAR(10)
);

CREATE INDEX IF NOT EXISTS idx_ps_endpoints_aors
    ON ps_endpoints (aors);
--------------------------------------------------------
-- TABELA PS_CONTACTS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_contacts (
    id                  VARCHAR(255) PRIMARY KEY,
    uri                 VARCHAR(255),
    expiration_time     BIGINT,
    qualify_frequency   INTEGER,
    outbound_proxy      VARCHAR(40),
    path                TEXT,
    user_agent          VARCHAR(255),
    qualify_timeout     DOUBLE PRECISION,
    reg_server          VARCHAR(20),
    authenticate_qualify VARCHAR(10),
    via_addr            VARCHAR(40),
    via_port            INTEGER,
    call_id             VARCHAR(255),
    endpoint            VARCHAR(40),
    prune_on_boot       VARCHAR(10)
);

CREATE INDEX IF NOT EXISTS idx_ps_contacts_endpoint
    ON ps_contacts (endpoint);

CREATE INDEX IF NOT EXISTS idx_ps_contacts_exp
    ON ps_contacts (expiration_time);


--------------------------------------------------------
-- TABELA PS_DOMAIN_ALIASES
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_domain_aliases (
    id      VARCHAR(40) PRIMARY KEY,
    domain  VARCHAR(80)
);


--------------------------------------------------------
-- TABELA PS_ENDPOINT_ID_IPS
-- (Identificar ramais por IP ao invés de registrar)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_endpoint_id_ips (
    id         VARCHAR(40) PRIMARY KEY,
    endpoint   VARCHAR(40),
    match      VARCHAR(80)
);
--------------------------------------------------------
-- TABELA PS_GLOBALS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_globals (
    id                                   VARCHAR(40) PRIMARY KEY,
    max_forwards                         INTEGER,
    user_agent                           VARCHAR(255),
    default_outbound_endpoint            VARCHAR(40),
    debug                                VARCHAR(40),
    endpoint_identifier_order            VARCHAR(80),
    max_initial_qualify_time             INTEGER,
    default_from_user                    VARCHAR(80),
    keep_alive_interval                  INTEGER,
    regcontext                           VARCHAR(80),
    contact_expiration_check_interval    INTEGER,
    default_voicemail_extension          VARCHAR(40),
    disable_multi_domain                 VARCHAR(10),
    unidentified_request_count           INTEGER,
    unidentified_request_period          INTEGER,
    unidentified_request_prune_interval  INTEGER,
    default_realm                        VARCHAR(40),
    mwi_tps_queue_high                   INTEGER,
    mwi_tps_queue_low                    INTEGER,
    mwi_disable_initial_unsolicited      VARCHAR(10),
    ignore_uri_user_options              VARCHAR(10)
);


--------------------------------------------------------
-- TABELA PS_TRANSPORTS
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_transports (
    id                          VARCHAR(40) PRIMARY KEY,
    async_operations            INTEGER,
    bind                        VARCHAR(40),
    ca_list_file                VARCHAR(200),
    cert_file                   VARCHAR(200),
    cipher                      VARCHAR(200),
    domain                      VARCHAR(40),
    external_media_address      VARCHAR(40),
    external_signaling_address  VARCHAR(40),
    external_signaling_port     INTEGER,
    method                      VARCHAR(20),
    local_net                   VARCHAR(40),
    password                    VARCHAR(40),
    priv_key_file               VARCHAR(200),
    protocol                    VARCHAR(20),
    require_client_cert         VARCHAR(10),
    verify_client               VARCHAR(10),
    verify_server               VARCHAR(10),
    tos                         VARCHAR(10),
    cos                         INTEGER,
    allow_reload                VARCHAR(10)
);


--------------------------------------------------------
-- TABELA PS_REGISTRATIONS
-- (troncos que precisam registrar em um servidor SIP remoto)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS ps_registrations (
    id                          VARCHAR(40) PRIMARY KEY,
    client_uri                  VARCHAR(255),
    server_uri                  VARCHAR(255),
    contact_user                VARCHAR(40),
    auth_rejection_permanent    VARCHAR(10),
    outbound_auth               VARCHAR(40),
    outbound_proxy              VARCHAR(40),
    transport                   VARCHAR(40),
    expiration                  INTEGER,
    max_retries                 INTEGER,
    retry_interval              INTEGER,
    forbidden_retry_interval    INTEGER,
    support_path                VARCHAR(10),
    fatal_retry_interval        INTEGER,
    line                        VARCHAR(10),
    endpoint                    VARCHAR(40)
);
--------------------------------------------------------
-- TABELA DE FILAS PARA ASTERISK REALTIME
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS queues (
    name                    VARCHAR(128) PRIMARY KEY,
    musiconhold             VARCHAR(128),
    announce                VARCHAR(128),
    context                 VARCHAR(128),
    timeout                 INTEGER,
    monitor_join            BOOLEAN,
    monitor_format          VARCHAR(16),
    queue_youarenext        VARCHAR(128),
    queue_thereare          VARCHAR(128),
    queue_callswaiting      VARCHAR(128),
    queue_holdtime          VARCHAR(128),
    queue_minutes           VARCHAR(128),
    queue_seconds           VARCHAR(128),
    queue_lessthan          VARCHAR(128),
    queue_thankyou          VARCHAR(128),
    queue_reporthold        VARCHAR(128),
    announce_frequency      INTEGER,
    announce_round_seconds  INTEGER,
    announce_holdtime       VARCHAR(128),
    retry                   INTEGER,
    wrapuptime              INTEGER,
    maxlen                  INTEGER,
    servicelevel            INTEGER,
    strategy                VARCHAR(32),
    joinempty               VARCHAR(32),
    leavewhenempty          VARCHAR(32),
    eventmemberstatus       BOOLEAN,
    eventwhencalled         BOOLEAN,
    reportholdtime          BOOLEAN,
    memberdelay             INTEGER,
    weight                  INTEGER,
    timeoutrestart          BOOLEAN
);


--------------------------------------------------------
-- TABELA DE MEMBROS DE FILA PARA ASTERISK REALTIME
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS queue_member_table (
    queue_name      VARCHAR(128) NOT NULL,
    interface       VARCHAR(128) NOT NULL,
    membername      VARCHAR(40),
    penalty         INTEGER DEFAULT 0,
    paused          INTEGER DEFAULT 0,
    PRIMARY KEY (queue_name, interface)
);
--------------------------------------------------------
-- TABELA CDR (Call Detail Record)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS cdr (
    calldate       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    clid           VARCHAR(80)   NOT NULL,
    src            VARCHAR(80)   NOT NULL,
    dst            VARCHAR(80)   NOT NULL,
    dcontext       VARCHAR(80)   NOT NULL,
    channel        VARCHAR(80)   NOT NULL,
    dstchannel     VARCHAR(80)   NOT NULL,
    lastapp        VARCHAR(80)   NOT NULL,
    lastdata       VARCHAR(80)   NOT NULL,
    duration       INTEGER       NOT NULL,
    billsec        INTEGER       NOT NULL,
    disposition    VARCHAR(45)   NOT NULL,
    amaflags       INTEGER       NOT NULL,
    accountcode    VARCHAR(20),
    uniqueid       VARCHAR(150)  NOT NULL,
    userfield      VARCHAR(255),
    peeraccount    VARCHAR(20),
    linkedid       VARCHAR(150),
    sequence       INTEGER
);

--------------------------------------------------------
-- ÍNDICES PARA CDR
--------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_cdr_calldate
    ON cdr (calldate);

CREATE INDEX IF NOT EXISTS idx_cdr_src_dst
    ON cdr (src, dst);
--------------------------------------------------------
-- TABELA CEL (Call Event Log)
--------------------------------------------------------
CREATE TABLE IF NOT EXISTS cel (
    eventtime     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    eventtype     VARCHAR(30),
    userdeftype   VARCHAR(255),
    cid_name      VARCHAR(80),
    cid_num       VARCHAR(80),
    cid_ani       VARCHAR(80),
    cid_rdnis     VARCHAR(80),
    cid_dnid      VARCHAR(80),
    exten         VARCHAR(80),
    context       VARCHAR(80),
    channame      VARCHAR(80),
    appname       VARCHAR(80),
    appdata       VARCHAR(255),
    amaflags      INTEGER,
    accountcode   VARCHAR(20),
    peeraccount   VARCHAR(20),
    uniqueid      VARCHAR(150),
    linkedid      VARCHAR(150),
    userfield     VARCHAR(255),
    peer          VARCHAR(80),
    extra         VARCHAR(512)
);

--------------------------------------------------------
-- ÍNDICES CEL
--------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_cel_eventtime
    ON cel (eventtime);

CREATE INDEX IF NOT EXISTS idx_cel_uniqueid
    ON cel (uniqueid);

CREATE INDEX IF NOT EXISTS idx_cel_linkedid
    ON cel (linkedid);

--------------------------------------------------------
-- FINALIZAÇÃO
--------------------------------------------------------
SELECT 'PBX_ASTERISK_REALTIME_OK' AS status;

