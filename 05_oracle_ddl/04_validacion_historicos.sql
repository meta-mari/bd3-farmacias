-- ============================================================
-- Validación de históricos y datos actuales
-- Schema objetivo: FARMACIAS_BD3
-- ============================================================

SELECT USER AS usuario_actual FROM dual;

-- ============================================================
-- Titularidad actual desde FARMACIA
-- ============================================================

SELECT
    f.id_farmacia,
    f.nombre_farmacia,
    p.id_propietario,
    p.nombre_propietario AS propietario_actual
FROM farmacia f
LEFT JOIN propietario p
  ON p.id_propietario = f.id_propietario_actual
ORDER BY f.id_farmacia;

-- ============================================================
-- Histórico completo de titularidad
-- ============================================================

SELECT
    h.id_farmacia,
    f.nombre_farmacia,
    h.id_propietario,
    p.nombre_propietario,
    h.fecha_inicio_titularidad,
    h.fecha_fin_titularidad,
    CASE
        WHEN h.fecha_fin_titularidad IS NULL THEN 'VIGENTE'
        ELSE 'CERRADO'
    END AS estado_historico,
    h.motivo_cambio
FROM historico_titularidad_farmacia h
JOIN farmacia f
  ON f.id_farmacia = h.id_farmacia
JOIN propietario p
  ON p.id_propietario = h.id_propietario
ORDER BY h.id_farmacia, h.fecha_inicio_titularidad;

-- ============================================================
-- Precio actual desde FARMACIA_MEDICAMENTO
-- ============================================================

SELECT
    fm.id_farmacia,
    f.nombre_farmacia,
    fm.id_medicamento,
    m.nombre_comercial,
    fm.precio_actual
FROM farmacia_medicamento fm
JOIN farmacia f
  ON f.id_farmacia = fm.id_farmacia
JOIN medicamento m
  ON m.id_medicamento = fm.id_medicamento
ORDER BY fm.id_farmacia, fm.id_medicamento;

-- ============================================================
-- Histórico completo de precios
-- ============================================================

SELECT
    hp.id_farmacia,
    f.nombre_farmacia,
    hp.id_medicamento,
    m.nombre_comercial,
    hp.precio,
    hp.fecha_inicio_vigencia,
    hp.fecha_fin_vigencia,
    CASE
        WHEN hp.fecha_fin_vigencia IS NULL THEN 'VIGENTE'
        ELSE 'REEMPLAZADO'
    END AS estado_historico,
    hp.motivo_cambio_precio
FROM historico_precio_medicamento hp
JOIN farmacia f
  ON f.id_farmacia = hp.id_farmacia
JOIN medicamento m
  ON m.id_medicamento = hp.id_medicamento
ORDER BY hp.id_farmacia, hp.id_medicamento, hp.fecha_inicio_vigencia;

-- ============================================================
-- Vistas de validación global
-- Estas consultas deben devolver 0 filas.
-- ============================================================

SELECT 'VW_MEDICAMENTOS_SIN_DROGA' AS validacion, COUNT(*) AS inconsistencias
FROM vw_medicamentos_sin_droga
UNION ALL
SELECT 'VW_FARMACIAS_SIN_MEDICAMENTO', COUNT(*)
FROM vw_farmacias_sin_medicamento
UNION ALL
SELECT 'VW_MEDICAMENTOS_NO_VENDIDOS', COUNT(*)
FROM vw_medicamentos_no_vendidos
UNION ALL
SELECT 'VW_INCONSISTENCIA_TITULARIDAD', COUNT(*)
FROM vw_inconsistencia_titularidad
UNION ALL
SELECT 'VW_INCONSISTENCIA_PRECIO', COUNT(*)
FROM vw_inconsistencia_precio
ORDER BY 1;
