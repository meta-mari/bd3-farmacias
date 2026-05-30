# Diccionario de datos y trazabilidad
## Sistema de registro de farmacias

## 1. Clasificación de tablas

| Tabla | Tipo | Descripción |
|---|---|---|
| CIUDAD | Catálogo | Catálogo geográfico de ciudades y provincias. |
| DROGA | Catálogo | Catálogo farmacológico de drogas o principios activos. |
| MEDICAMENTO | Catálogo maestro operativo | Medicamentos registrados en el sistema. |
| PROPIETARIO | Maestra | Personas propietarias actuales o históricas de farmacias. |
| FARMACIA | Maestra | Farmacias registradas en el sistema. |
| MEDICAMENTO_DROGA | Asociativa | Composición de medicamentos por drogas. |
| FARMACIA_MEDICAMENTO | Asociativa con dato actual | Medicamentos vendidos por farmacias y precio actual. |
| HISTORICO_TITULARIDAD_FARMACIA | Histórica | Histórico de propietarios por farmacia. |
| HISTORICO_PRECIO_MEDICAMENTO | Histórica | Histórico de precios por farmacia y medicamento. |

## 2. Diccionario de datos

### 2.1. CIUDAD

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_ciudad | NUMBER(10) | No | PK | Identificador técnico de ciudad. |
| nombre_ciudad | VARCHAR2(100) | No | UQ con provincia | Nombre de la ciudad. |
| provincia | VARCHAR2(100) | No | UQ con nombre_ciudad | Provincia a la que pertenece la ciudad. |
| cantidad_habitantes | NUMBER(10) | No | CHECK | Cantidad de habitantes, mayor o igual a cero. |
| superficie | NUMBER(12,2) | No | CHECK | Superficie de la ciudad, mayor que cero. |

Restricciones:
- PK_CIUDAD.
- UQ_CIUDAD_NOMBRE_PROV.
- CK_CIUDAD_HABITANTES.
- CK_CIUDAD_SUPERFICIE.

### 2.2. DROGA

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_droga | NUMBER(10) | No | PK | Identificador técnico de droga. |
| nombre_droga | VARCHAR2(150) | No | UQ | Nombre de la droga o principio activo. |

Restricciones:
- PK_DROGA.
- UQ_DROGA_NOMBRE.

### 2.3. MEDICAMENTO

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_medicamento | NUMBER(10) | No | PK | Identificador del medicamento. |
| nombre_comercial | VARCHAR2(150) | No |  | Nombre comercial del medicamento. |
| id_medicamento_complementador | NUMBER(10) | Sí | FK | Medicamento que complementa al medicamento actual. |

Restricciones:
- PK_MEDICAMENTO.
- FK_MED_COMPLEMENTADOR.
- CK_MED_NO_AUTOCOMP.

Regla:
- Un medicamento no puede complementarse a sí mismo.
- Un medicamento puede ser complementado por cero o un medicamento.
- Un medicamento puede complementar a varios medicamentos.

### 2.4. PROPIETARIO

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_propietario | NUMBER(10) | No | PK | Identificador técnico del propietario. |
| dni | VARCHAR2(20) | No | UQ | DNI único del propietario. |
| nombre_propietario | VARCHAR2(150) | No |  | Nombre del propietario. |
| calle | VARCHAR2(150) | No |  | Calle del domicilio. |
| numero | VARCHAR2(20) | No |  | Número del domicilio. |
| codigo_postal | VARCHAR2(20) | No |  | Código postal. |
| id_ciudad_domicilio | NUMBER(10) | No | FK | Ciudad del domicilio del propietario. |

Restricciones:
- PK_PROPIETARIO.
- UQ_PROPIETARIO_DNI.
- FK_PROP_CIUDAD_DOM.

### 2.5. FARMACIA

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_farmacia | NUMBER(10) | No | PK | Identificador técnico de farmacia. |
| nombre_farmacia | VARCHAR2(150) | No | UQ | Nombre único de la farmacia. |
| calle | VARCHAR2(150) | No |  | Calle del domicilio de la farmacia. |
| numero | VARCHAR2(20) | No |  | Número del domicilio de la farmacia. |
| codigo_postal | VARCHAR2(20) | No |  | Código postal de la farmacia. |
| id_ciudad | NUMBER(10) | No | FK | Ciudad donde se ubica la farmacia. |
| id_propietario_actual | NUMBER(10) | Sí | FK, UQ | Propietario actual, opcional. |

Restricciones:
- PK_FARMACIA.
- UQ_FARMACIA_NOMBRE.
- UQ_FARMACIA_PROP_ACTUAL.
- FK_FARMACIA_CIUDAD.
- FK_FARMACIA_PROP_ACTUAL.

Regla:
- Una farmacia puede no tener propietario.
- Un propietario puede figurar como propietario actual de máximo una farmacia.

### 2.6. MEDICAMENTO_DROGA

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_medicamento | NUMBER(10) | No | PK, FK | Medicamento compuesto por la droga. |
| id_droga | NUMBER(10) | No | PK, FK | Droga que compone al medicamento. |

Restricciones:
- PK_MEDICAMENTO_DROGA.
- FK_MD_MEDICAMENTO.
- FK_MD_DROGA.

Regla:
- Todo medicamento debe tener al menos una droga. Esta regla se valida por carga/proceso y mediante vista de control VW_MEDICAMENTOS_SIN_DROGA.

### 2.7. FARMACIA_MEDICAMENTO

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_farmacia | NUMBER(10) | No | PK, FK | Farmacia que vende el medicamento. |
| id_medicamento | NUMBER(10) | No | PK, FK | Medicamento vendido. |
| precio_actual | NUMBER(12,2) | No | CHECK | Precio actual del medicamento en la farmacia. |

Restricciones:
- PK_FARMACIA_MEDICAMENTO.
- FK_FM_FARMACIA.
- FK_FM_MEDICAMENTO.
- CK_FM_PRECIO_ACTUAL.

Regla:
- El precio actual debe ser mayor que cero.
- El precio actual debe coincidir con el registro vigente de HISTORICO_PRECIO_MEDICAMENTO.

### 2.8. HISTORICO_TITULARIDAD_FARMACIA

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_hist_titularidad | NUMBER(10) | No | PK | Identificador del registro histórico. |
| id_farmacia | NUMBER(10) | No | FK | Farmacia cuya titularidad se registra. |
| id_propietario | NUMBER(10) | No | FK | Propietario correspondiente al periodo. |
| fecha_inicio_titularidad | TIMESTAMP | No | UQ con id_farmacia | Inicio del periodo de titularidad. |
| fecha_fin_titularidad | TIMESTAMP | Sí | CHECK | Fin del periodo; NULL indica vigente. |
| motivo_cambio | VARCHAR2(255) | Sí |  | Motivo del cambio de titularidad. |

Restricciones:
- PK_HIST_TITULARIDAD.
- FK_HT_FARMACIA.
- FK_HT_PROPIETARIO.
- UQ_HT_FARMACIA_INICIO.
- CK_HT_FECHAS.
- UX_HT_UNA_TITULARIDAD_VIGENTE.

Reglas:
- Una farmacia puede tener como máximo una titularidad vigente.
- Los periodos deben tener fin posterior al inicio.
- El procedimiento REGISTRAR_TITULARIDAD_FARMACIA cierra la titularidad vigente anterior, inserta la nueva y actualiza FARMACIA.id_propietario_actual.

### 2.9. HISTORICO_PRECIO_MEDICAMENTO

| Columna | Tipo Oracle | Nulo | Clave | Descripción |
|---|---|---:|---|---|
| id_hist_precio | NUMBER(10) | No | PK | Identificador del registro histórico de precio. |
| id_farmacia | NUMBER(10) | No | FK compuesta | Farmacia del par farmacia-medicamento. |
| id_medicamento | NUMBER(10) | No | FK compuesta | Medicamento del par farmacia-medicamento. |
| precio | NUMBER(12,2) | No | CHECK | Precio durante el periodo. |
| fecha_inicio_vigencia | TIMESTAMP | No | UQ con par | Inicio de vigencia del precio. |
| fecha_fin_vigencia | TIMESTAMP | Sí | CHECK | Fin de vigencia; NULL indica vigente. |
| motivo_cambio_precio | VARCHAR2(255) | Sí |  | Motivo del cambio de precio. |

Restricciones:
- PK_HIST_PRECIO.
- FK_HP_FARMACIA_MEDICAMENTO.
- UQ_HP_FM_INICIO.
- CK_HP_PRECIO.
- CK_HP_FECHAS.
- UX_HP_UN_PRECIO_VIGENTE.

Reglas:
- Un par farmacia-medicamento puede tener como máximo un precio vigente.
- Los periodos deben tener fin posterior al inicio.
- El procedimiento REGISTRAR_PRECIO_MEDICAMENTO cierra el precio vigente anterior, inserta el nuevo y actualiza FARMACIA_MEDICAMENTO.precio_actual.

## 3. Reglas de integridad global

| Regla | Mecanismo |
|---|---|
| Nombre de farmacia único | UQ_FARMACIA_NOMBRE |
| DNI de propietario único | UQ_PROPIETARIO_DNI |
| Ciudad única por nombre y provincia | UQ_CIUDAD_NOMBRE_PROV |
| Precio actual mayor que cero | CK_FM_PRECIO_ACTUAL |
| Precio histórico mayor que cero | CK_HP_PRECIO |
| Fechas de titularidad coherentes | CK_HT_FECHAS |
| Fechas de precio coherentes | CK_HP_FECHAS |
| Una titularidad vigente por farmacia | UX_HT_UNA_TITULARIDAD_VIGENTE |
| Un precio vigente por farmacia-medicamento | UX_HP_UN_PRECIO_VIGENTE |
| Medicamento no se complementa a sí mismo | CK_MED_NO_AUTOCOMP |
| Sin medicamentos sin droga | VW_MEDICAMENTOS_SIN_DROGA |
| Sin farmacias sin medicamento | VW_FARMACIAS_SIN_MEDICAMENTO |
| Sin medicamentos no vendidos | VW_MEDICAMENTOS_NO_VENDIDOS |
| Titularidad actual consistente | VW_INCONSISTENCIA_TITULARIDAD |
| Precio actual consistente | VW_INCONSISTENCIA_PRECIO |

## 4. Matriz de trazabilidad de requisitos

| Requisito del enunciado | Implementación |
|---|---|
| Registrar farmacias | Tabla FARMACIA |
| Farmacia con nombre único | FARMACIA.nombre_farmacia + UQ_FARMACIA_NOMBRE |
| Farmacia con domicilio | FARMACIA.calle, numero, codigo_postal |
| Farmacia ubicada en una ciudad | FARMACIA.id_ciudad FK a CIUDAD |
| Una ciudad tiene varias farmacias | Relación CIUDAD 1:N FARMACIA |
| Ciudad identificada por nombre y provincia | UQ_CIUDAD_NOMBRE_PROV |
| Ciudad con habitantes y superficie | CIUDAD.cantidad_habitantes, superficie |
| Farmacia puede tener propietario | FARMACIA.id_propietario_actual nullable |
| Puede haber farmacias sin propietario | id_propietario_actual permite NULL |
| Cada propietario tiene solo una farmacia actual | UQ_FARMACIA_PROP_ACTUAL |
| Propietario con DNI único | PROPIETARIO.dni + UQ_PROPIETARIO_DNI |
| Domicilio compuesto de propietario | PROPIETARIO.calle, numero, codigo_postal, id_ciudad_domicilio |
| Farmacia vende varios medicamentos | FARMACIA_MEDICAMENTO |
| Medicamento se vende en varias farmacias | FARMACIA_MEDICAMENTO |
| Precio depende de farmacia y medicamento | FARMACIA_MEDICAMENTO.precio_actual |
| Precio puede variar históricamente | HISTORICO_PRECIO_MEDICAMENTO |
| Medicamento con id único | MEDICAMENTO.id_medicamento |
| Medicamento con nombre comercial | MEDICAMENTO.nombre_comercial |
| Medicamento compuesto por drogas | MEDICAMENTO_DROGA |
| Droga reutilizable | DROGA + MEDICAMENTO_DROGA |
| Medicamento complementa a otros | MEDICAMENTO.id_medicamento_complementador |
| Medicamento complementado por uno solo | FK nullable autorreferenciada |
| Identificar catálogos | CIUDAD, DROGA, MEDICAMENTO |
| Identificar históricos | HISTORICO_TITULARIDAD_FARMACIA, HISTORICO_PRECIO_MEDICAMENTO |
| Diagramas de estado | Archivos PlantUML en 04_catalogos_historicos_estados |
