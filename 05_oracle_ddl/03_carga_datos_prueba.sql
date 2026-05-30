-- ============================================================
-- Sistema de registro de farmacias
-- Carga de datos de prueba
-- Schema objetivo: FARMACIAS_BD3
-- ============================================================

SELECT USER AS usuario_actual FROM dual;

-- ============================================================
-- Limpieza de datos de prueba, sin borrar estructura
-- ============================================================

DELETE FROM historico_precio_medicamento;
DELETE FROM historico_titularidad_farmacia;
DELETE FROM farmacia_medicamento;
DELETE FROM medicamento_droga;
DELETE FROM farmacia;
DELETE FROM propietario;
UPDATE medicamento SET id_medicamento_complementador = NULL;
DELETE FROM medicamento;
DELETE FROM droga;
DELETE FROM ciudad;

COMMIT;

-- ============================================================
-- Catálogo CIUDAD
-- ============================================================

INSERT INTO ciudad (id_ciudad, nombre_ciudad, provincia, cantidad_habitantes, superficie)
VALUES (1, 'Cochabamba', 'Cercado', 1000000, 391.00);

INSERT INTO ciudad (id_ciudad, nombre_ciudad, provincia, cantidad_habitantes, superficie)
VALUES (2, 'La Paz', 'Murillo', 940000, 472.00);

INSERT INTO ciudad (id_ciudad, nombre_ciudad, provincia, cantidad_habitantes, superficie)
VALUES (3, 'Santa Cruz de la Sierra', 'Andrés Ibáñez', 1900000, 535.00);

-- ============================================================
-- Catálogo DROGA
-- ============================================================

INSERT INTO droga (id_droga, nombre_droga)
VALUES (1, 'Paracetamol');

INSERT INTO droga (id_droga, nombre_droga)
VALUES (2, 'Cafeína');

INSERT INTO droga (id_droga, nombre_droga)
VALUES (3, 'Ibuprofeno');

INSERT INTO droga (id_droga, nombre_droga)
VALUES (4, 'Loratadina');

-- ============================================================
-- Catálogo maestro MEDICAMENTO
-- ============================================================

INSERT INTO medicamento (id_medicamento, nombre_comercial, id_medicamento_complementador)
VALUES (1, 'Analgésico Plus', NULL);

INSERT INTO medicamento (id_medicamento, nombre_comercial, id_medicamento_complementador)
VALUES (2, 'Gripasan Forte', 1);

INSERT INTO medicamento (id_medicamento, nombre_comercial, id_medicamento_complementador)
VALUES (3, 'Ibuprofeno Forte', NULL);

INSERT INTO medicamento (id_medicamento, nombre_comercial, id_medicamento_complementador)
VALUES (4, 'Antialérgico Día', NULL);

-- ============================================================
-- Composición MEDICAMENTO_DROGA
-- ============================================================

INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (1, 1);
INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (1, 2);
INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (2, 1);
INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (2, 2);
INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (3, 3);
INSERT INTO medicamento_droga (id_medicamento, id_droga) VALUES (4, 4);

-- ============================================================
-- Propietarios
-- ============================================================

INSERT INTO propietario (
    id_propietario,
    dni,
    nombre_propietario,
    calle,
    numero,
    codigo_postal,
    id_ciudad_domicilio
)
VALUES (1, '1234567', 'María Salazar', 'Av. América', '100', '0001', 1);

INSERT INTO propietario (
    id_propietario,
    dni,
    nombre_propietario,
    calle,
    numero,
    codigo_postal,
    id_ciudad_domicilio
)
VALUES (2, '2345678', 'Luis Rojas', 'Calle Bolívar', '220', '0002', 1);

INSERT INTO propietario (
    id_propietario,
    dni,
    nombre_propietario,
    calle,
    numero,
    codigo_postal,
    id_ciudad_domicilio
)
VALUES (3, '3456789', 'Ana Quiroga', 'Av. Arce', '330', '0003', 2);

-- ============================================================
-- Farmacias
-- Se insertan inicialmente sin propietario actual.
-- El procedimiento REGISTRAR_TITULARIDAD_FARMACIA actualiza el dato actual.
-- ============================================================

INSERT INTO farmacia (
    id_farmacia,
    nombre_farmacia,
    calle,
    numero,
    codigo_postal,
    id_ciudad,
    id_propietario_actual
)
VALUES (1, 'Farmacia Central', 'Av. Heroínas', '456', '0001', 1, NULL);

INSERT INTO farmacia (
    id_farmacia,
    nombre_farmacia,
    calle,
    numero,
    codigo_postal,
    id_ciudad,
    id_propietario_actual
)
VALUES (2, 'Farmacia Norte', 'Av. Blanco Galindo', '789', '0001', 1, NULL);

-- ============================================================
-- Titularidad histórica mediante procedimiento
-- ============================================================

CALL registrar_titularidad_farmacia(
    1,
    1,
    TO_TIMESTAMP('2026-01-01 09:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Alta inicial de titularidad'
);

CALL registrar_titularidad_farmacia(
    1,
    2,
    TO_TIMESTAMP('2026-03-01 10:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Cambio de propietario por transferencia'
);

CALL registrar_titularidad_farmacia(
    2,
    3,
    TO_TIMESTAMP('2026-02-01 08:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Alta inicial de titularidad'
);

-- ============================================================
-- Venta de medicamentos por farmacia
-- Precio inicial temporal: será sincronizado por procedimiento.
-- ============================================================

INSERT INTO farmacia_medicamento (id_farmacia, id_medicamento, precio_actual)
VALUES (1, 1, 1);

INSERT INTO farmacia_medicamento (id_farmacia, id_medicamento, precio_actual)
VALUES (1, 2, 1);

INSERT INTO farmacia_medicamento (id_farmacia, id_medicamento, precio_actual)
VALUES (2, 3, 1);

INSERT INTO farmacia_medicamento (id_farmacia, id_medicamento, precio_actual)
VALUES (2, 4, 1);

-- ============================================================
-- Histórico de precios mediante procedimiento
-- ============================================================

CALL registrar_precio_medicamento(
    1,
    1,
    10.50,
    TO_TIMESTAMP('2026-01-05 09:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Precio inicial'
);

CALL registrar_precio_medicamento(
    1,
    1,
    12.75,
    TO_TIMESTAMP('2026-03-10 09:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Ajuste por actualización de lista'
);

CALL registrar_precio_medicamento(
    1,
    2,
    18.90,
    TO_TIMESTAMP('2026-01-05 09:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Precio inicial'
);

CALL registrar_precio_medicamento(
    2,
    3,
    9.40,
    TO_TIMESTAMP('2026-02-05 11:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Precio inicial'
);

CALL registrar_precio_medicamento(
    2,
    4,
    15.20,
    TO_TIMESTAMP('2026-02-05 11:30:00', 'YYYY-MM-DD HH24:MI:SS'),
    'Precio inicial'
);

COMMIT;

-- ============================================================
-- Validación rápida de carga
-- ============================================================

SELECT 'CIUDAD' AS tabla, COUNT(*) AS cantidad FROM ciudad
UNION ALL
SELECT 'DROGA', COUNT(*) FROM droga
UNION ALL
SELECT 'MEDICAMENTO', COUNT(*) FROM medicamento
UNION ALL
SELECT 'MEDICAMENTO_DROGA', COUNT(*) FROM medicamento_droga
UNION ALL
SELECT 'PROPIETARIO', COUNT(*) FROM propietario
UNION ALL
SELECT 'FARMACIA', COUNT(*) FROM farmacia
UNION ALL
SELECT 'FARMACIA_MEDICAMENTO', COUNT(*) FROM farmacia_medicamento
UNION ALL
SELECT 'HISTORICO_TITULARIDAD_FARMACIA', COUNT(*) FROM historico_titularidad_farmacia
UNION ALL
SELECT 'HISTORICO_PRECIO_MEDICAMENTO', COUNT(*) FROM historico_precio_medicamento
ORDER BY 1;
