-- ============================================================
-- Modelo lógico relacional base para ER/Studio
-- Sistema: Registro de Farmacias
-- DBMS objetivo: Oracle 19c
-- Propósito: servir como base para generar/replicar el modelo
-- lógico en notación Crow's Foot.
-- ============================================================

CREATE TABLE ciudad (
    id_ciudad              NUMBER(10),
    nombre_ciudad          VARCHAR2(100) NOT NULL,
    provincia              VARCHAR2(100) NOT NULL,
    cantidad_habitantes    NUMBER(10) NOT NULL,
    superficie             NUMBER(12,2) NOT NULL,

    CONSTRAINT pk_ciudad PRIMARY KEY (id_ciudad),
    CONSTRAINT uq_ciudad_nombre_prov UNIQUE (nombre_ciudad, provincia),
    CONSTRAINT ck_ciudad_habitantes CHECK (cantidad_habitantes >= 0),
    CONSTRAINT ck_ciudad_superficie CHECK (superficie > 0)
);

CREATE TABLE propietario (
    id_propietario         NUMBER(10),
    dni                    VARCHAR2(20) NOT NULL,
    nombre_propietario     VARCHAR2(150) NOT NULL,
    calle                  VARCHAR2(150) NOT NULL,
    numero                 VARCHAR2(20) NOT NULL,
    codigo_postal          VARCHAR2(20) NOT NULL,
    id_ciudad_domicilio    NUMBER(10) NOT NULL,

    CONSTRAINT pk_propietario PRIMARY KEY (id_propietario),
    CONSTRAINT uq_propietario_dni UNIQUE (dni),
    CONSTRAINT fk_prop_ciudad_dom FOREIGN KEY (id_ciudad_domicilio)
        REFERENCES ciudad (id_ciudad)
);

CREATE TABLE farmacia (
    id_farmacia             NUMBER(10),
    nombre_farmacia         VARCHAR2(150) NOT NULL,
    calle                   VARCHAR2(150) NOT NULL,
    numero                  VARCHAR2(20) NOT NULL,
    codigo_postal           VARCHAR2(20) NOT NULL,
    id_ciudad               NUMBER(10) NOT NULL,
    id_propietario_actual   NUMBER(10),

    CONSTRAINT pk_farmacia PRIMARY KEY (id_farmacia),
    CONSTRAINT uq_farmacia_nombre UNIQUE (nombre_farmacia),
    CONSTRAINT uq_farmacia_prop_actual UNIQUE (id_propietario_actual),
    CONSTRAINT fk_farmacia_ciudad FOREIGN KEY (id_ciudad)
        REFERENCES ciudad (id_ciudad),
    CONSTRAINT fk_farmacia_prop_actual FOREIGN KEY (id_propietario_actual)
        REFERENCES propietario (id_propietario)
);

CREATE TABLE medicamento (
    id_medicamento                  NUMBER(10),
    nombre_comercial                VARCHAR2(150) NOT NULL,
    id_medicamento_complementador   NUMBER(10),

    CONSTRAINT pk_medicamento PRIMARY KEY (id_medicamento),
    CONSTRAINT fk_med_complementador FOREIGN KEY (id_medicamento_complementador)
        REFERENCES medicamento (id_medicamento),
    CONSTRAINT ck_med_no_autocomp CHECK (
        id_medicamento_complementador IS NULL
        OR id_medicamento_complementador <> id_medicamento
    )
);

CREATE TABLE droga (
    id_droga        NUMBER(10),
    nombre_droga    VARCHAR2(150) NOT NULL,

    CONSTRAINT pk_droga PRIMARY KEY (id_droga),
    CONSTRAINT uq_droga_nombre UNIQUE (nombre_droga)
);

CREATE TABLE medicamento_droga (
    id_medicamento  NUMBER(10) NOT NULL,
    id_droga        NUMBER(10) NOT NULL,

    CONSTRAINT pk_medicamento_droga PRIMARY KEY (id_medicamento, id_droga),
    CONSTRAINT fk_md_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento),
    CONSTRAINT fk_md_droga FOREIGN KEY (id_droga)
        REFERENCES droga (id_droga)
);

CREATE TABLE farmacia_medicamento (
    id_farmacia      NUMBER(10) NOT NULL,
    id_medicamento   NUMBER(10) NOT NULL,
    precio_actual    NUMBER(12,2) NOT NULL,

    CONSTRAINT pk_farmacia_medicamento PRIMARY KEY (id_farmacia, id_medicamento),
    CONSTRAINT fk_fm_farmacia FOREIGN KEY (id_farmacia)
        REFERENCES farmacia (id_farmacia),
    CONSTRAINT fk_fm_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento),
    CONSTRAINT ck_fm_precio_actual CHECK (precio_actual > 0)
);

CREATE TABLE historico_titularidad_farmacia (
    id_hist_titularidad       NUMBER(10),
    id_farmacia               NUMBER(10) NOT NULL,
    id_propietario            NUMBER(10) NOT NULL,
    fecha_inicio_titularidad  TIMESTAMP NOT NULL,
    fecha_fin_titularidad     TIMESTAMP,
    motivo_cambio             VARCHAR2(255),

    CONSTRAINT pk_hist_titularidad PRIMARY KEY (id_hist_titularidad),
    CONSTRAINT fk_ht_farmacia FOREIGN KEY (id_farmacia)
        REFERENCES farmacia (id_farmacia),
    CONSTRAINT fk_ht_propietario FOREIGN KEY (id_propietario)
        REFERENCES propietario (id_propietario),
    CONSTRAINT uq_ht_farmacia_inicio UNIQUE (id_farmacia, fecha_inicio_titularidad),
    CONSTRAINT ck_ht_fechas CHECK (
        fecha_fin_titularidad IS NULL
        OR fecha_fin_titularidad > fecha_inicio_titularidad
    )
);

CREATE TABLE historico_precio_medicamento (
    id_hist_precio          NUMBER(10),
    id_farmacia             NUMBER(10) NOT NULL,
    id_medicamento          NUMBER(10) NOT NULL,
    precio                  NUMBER(12,2) NOT NULL,
    fecha_inicio_vigencia   TIMESTAMP NOT NULL,
    fecha_fin_vigencia      TIMESTAMP,
    motivo_cambio_precio    VARCHAR2(255),

    CONSTRAINT pk_hist_precio PRIMARY KEY (id_hist_precio),
    CONSTRAINT fk_hp_farmacia_medicamento FOREIGN KEY (id_farmacia, id_medicamento)
        REFERENCES farmacia_medicamento (id_farmacia, id_medicamento),
    CONSTRAINT uq_hp_fm_inicio UNIQUE (id_farmacia, id_medicamento, fecha_inicio_vigencia),
    CONSTRAINT ck_hp_precio CHECK (precio > 0),
    CONSTRAINT ck_hp_fechas CHECK (
        fecha_fin_vigencia IS NULL
        OR fecha_fin_vigencia > fecha_inicio_vigencia
    )
);
