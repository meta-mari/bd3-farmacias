-- ============================================================
-- Creación de schema/usuario para el proyecto Farmacias
-- Oracle 19c
-- Ejecutar conectado como SYS o SYSTEM dentro de la PDB correspondiente
-- Ejemplo de PDB: ORCLPDB1, XEPDB1, FREEPDB1
-- ============================================================

-- Verificar contenedor actual
SHOW CON_NAME;

-- Crear usuario/schema
CREATE USER farmacias_bd3
IDENTIFIED BY FarmaciasBD3_2026
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON users;

-- Permisos mínimos para el trabajo académico
GRANT CREATE SESSION TO farmacias_bd3;
GRANT CREATE TABLE TO farmacias_bd3;
GRANT CREATE VIEW TO farmacias_bd3;
GRANT CREATE SEQUENCE TO farmacias_bd3;
GRANT CREATE TRIGGER TO farmacias_bd3;
GRANT CREATE PROCEDURE TO farmacias_bd3;

-- Permiso útil para identity columns y objetos asociados
GRANT CREATE ANY INDEX TO farmacias_bd3;

-- Verificación
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'FARMACIAS_BD3';
