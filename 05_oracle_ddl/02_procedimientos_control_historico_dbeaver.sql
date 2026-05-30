-- ============================================================
-- Sistema de registro de farmacias
-- Procedimientos de control histórico
-- Compatible con DBeaver / Oracle 19c
-- Schema objetivo: FARMACIAS_BD3
-- ============================================================

SELECT USER AS usuario_actual FROM dual;

-- ============================================================
-- Crear procedimiento REGISTRAR_TITULARIDAD_FARMACIA
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE q'[
CREATE OR REPLACE PROCEDURE registrar_titularidad_farmacia (
    p_id_farmacia      IN NUMBER,
    p_id_propietario   IN NUMBER,
    p_fecha_inicio     IN TIMESTAMP,
    p_motivo_cambio    IN VARCHAR2
)
AS
    v_dummy             NUMBER;
    v_id_farmacia       NUMBER := p_id_farmacia;
    v_id_propietario    NUMBER := p_id_propietario;
    v_fecha_inicio      TIMESTAMP := p_fecha_inicio;
    v_motivo_cambio     VARCHAR2(255) := p_motivo_cambio;
BEGIN
    SELECT 1
    INTO v_dummy
    FROM farmacia
    WHERE id_farmacia = v_id_farmacia
    FOR UPDATE;

    SELECT 1
    INTO v_dummy
    FROM propietario
    WHERE id_propietario = v_id_propietario;

    UPDATE historico_titularidad_farmacia
    SET fecha_fin_titularidad = v_fecha_inicio
    WHERE id_farmacia = v_id_farmacia
      AND fecha_fin_titularidad IS NULL;

    INSERT INTO historico_titularidad_farmacia (
        id_farmacia,
        id_propietario,
        fecha_inicio_titularidad,
        fecha_fin_titularidad,
        motivo_cambio
    )
    VALUES (
        v_id_farmacia,
        v_id_propietario,
        v_fecha_inicio,
        NULL,
        v_motivo_cambio
    );

    UPDATE farmacia
    SET id_propietario_actual = v_id_propietario
    WHERE id_farmacia = v_id_farmacia;
END;
]';
END;

-- ============================================================
-- Crear procedimiento REGISTRAR_PRECIO_MEDICAMENTO
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE q'[
CREATE OR REPLACE PROCEDURE registrar_precio_medicamento (
    p_id_farmacia       IN NUMBER,
    p_id_medicamento    IN NUMBER,
    p_precio            IN NUMBER,
    p_fecha_inicio      IN TIMESTAMP,
    p_motivo_cambio     IN VARCHAR2
)
AS
    v_dummy             NUMBER;
    v_id_farmacia       NUMBER := p_id_farmacia;
    v_id_medicamento    NUMBER := p_id_medicamento;
    v_precio            NUMBER := p_precio;
    v_fecha_inicio      TIMESTAMP := p_fecha_inicio;
    v_motivo_cambio     VARCHAR2(255) := p_motivo_cambio;
BEGIN
    IF v_precio <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El precio debe ser mayor a cero.');
    END IF;

    SELECT 1
    INTO v_dummy
    FROM farmacia_medicamento
    WHERE id_farmacia = v_id_farmacia
      AND id_medicamento = v_id_medicamento
    FOR UPDATE;

    UPDATE historico_precio_medicamento
    SET fecha_fin_vigencia = v_fecha_inicio
    WHERE id_farmacia = v_id_farmacia
      AND id_medicamento = v_id_medicamento
      AND fecha_fin_vigencia IS NULL;

    INSERT INTO historico_precio_medicamento (
        id_farmacia,
        id_medicamento,
        precio,
        fecha_inicio_vigencia,
        fecha_fin_vigencia,
        motivo_cambio_precio
    )
    VALUES (
        v_id_farmacia,
        v_id_medicamento,
        v_precio,
        v_fecha_inicio,
        NULL,
        v_motivo_cambio
    );

    UPDATE farmacia_medicamento
    SET precio_actual = v_precio
    WHERE id_farmacia = v_id_farmacia
      AND id_medicamento = v_id_medicamento;
END;
]';
END;

-- ============================================================
-- Vistas de validación de reglas globales
-- ============================================================

CREATE OR REPLACE VIEW vw_medicamentos_sin_droga AS
SELECT m.id_medicamento, m.nombre_comercial
FROM medicamento m
WHERE NOT EXISTS (
    SELECT 1
    FROM medicamento_droga md
    WHERE md.id_medicamento = m.id_medicamento
);

CREATE OR REPLACE VIEW vw_farmacias_sin_medicamento AS
SELECT f.id_farmacia, f.nombre_farmacia
FROM farmacia f
WHERE NOT EXISTS (
    SELECT 1
    FROM farmacia_medicamento fm
    WHERE fm.id_farmacia = f.id_farmacia
);

CREATE OR REPLACE VIEW vw_medicamentos_no_vendidos AS
SELECT m.id_medicamento, m.nombre_comercial
FROM medicamento m
WHERE NOT EXISTS (
    SELECT 1
    FROM farmacia_medicamento fm
    WHERE fm.id_medicamento = m.id_medicamento
);

CREATE OR REPLACE VIEW vw_inconsistencia_titularidad AS
SELECT
    f.id_farmacia,
    f.nombre_farmacia,
    f.id_propietario_actual,
    h.id_propietario AS id_propietario_vigente
FROM farmacia f
JOIN historico_titularidad_farmacia h
  ON h.id_farmacia = f.id_farmacia
 AND h.fecha_fin_titularidad IS NULL
WHERE NVL(f.id_propietario_actual, -1) <> h.id_propietario;

CREATE OR REPLACE VIEW vw_inconsistencia_precio AS
SELECT
    fm.id_farmacia,
    fm.id_medicamento,
    fm.precio_actual,
    hp.precio AS precio_vigente_historico
FROM farmacia_medicamento fm
JOIN historico_precio_medicamento hp
  ON hp.id_farmacia = fm.id_farmacia
 AND hp.id_medicamento = fm.id_medicamento
 AND hp.fecha_fin_vigencia IS NULL
WHERE fm.precio_actual <> hp.precio;

COMMIT;

SELECT object_type, object_name, status
FROM user_objects
WHERE object_name IN (
    'REGISTRAR_TITULARIDAD_FARMACIA',
    'REGISTRAR_PRECIO_MEDICAMENTO',
    'VW_MEDICAMENTOS_SIN_DROGA',
    'VW_FARMACIAS_SIN_MEDICAMENTO',
    'VW_MEDICAMENTOS_NO_VENDIDOS',
    'VW_INCONSISTENCIA_TITULARIDAD',
    'VW_INCONSISTENCIA_PRECIO'
)
ORDER BY object_type, object_name;
