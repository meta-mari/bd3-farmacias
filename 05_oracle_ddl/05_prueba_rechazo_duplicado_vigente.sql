-- ============================================================
-- Prueba de integridad: rechazo de duplicado vigente
-- Esta sentencia debe fallar con ORA-00001 por el índice único
-- UX_HT_UNA_TITULARIDAD_VIGENTE.
-- ============================================================

INSERT INTO historico_titularidad_farmacia (
    id_farmacia,
    id_propietario,
    fecha_inicio_titularidad,
    fecha_fin_titularidad,
    motivo_cambio
)
VALUES (
    1,
    2,
    TO_TIMESTAMP('2026-04-01 10:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    NULL,
    'Prueba de duplicado vigente'
);
