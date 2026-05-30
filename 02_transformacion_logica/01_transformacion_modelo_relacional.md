# Transformación del modelo conceptual Chen al modelo relacional lógico
## Sistema de registro de farmacias

## 1. Objetivo

Transformar el modelo conceptual ER en notación Chen al modelo relacional lógico, incorporando:

- Relaciones/tablas.
- Claves primarias.
- Claves foráneas.
- Restricciones de unicidad.
- Cardinalidad.
- Opcionalidad y obligatoriedad.
- Tipos de datos en estándar SQL.
- Catálogos.
- Tablas históricas.
- Reglas que requieren control adicional.

## 2. Criterios generales de transformación

### 2.1. Entidades fuertes

Cada entidad fuerte del modelo conceptual se transforma en una relación base:

- CIUDAD.
- FARMACIA.
- PROPIETARIO.
- MEDICAMENTO.
- DROGA.

### 2.2. Relaciones 1:M

Una relación 1:M se transforma colocando la FK en el lado N.

Aplicación:

- SE_UBICA_EN:
  - CIUDAD 1:N FARMACIA.
  - La FK queda en FARMACIA.

### 2.3. Relaciones 1:1 opcionales

Una relación 1:1 con un lado opcional puede implementarse colocando una FK nullable y UNIQUE en uno de los lados.

Aplicación:

- TIENE_PROPIETARIO_ACTUAL:
  - FARMACIA puede no tener propietario.
  - Cada propietario puede estar asociado como propietario actual de máximo una farmacia.
  - Se implementa con id_propietario_actual en FARMACIA:
    - Nullable.
    - FK hacia PROPIETARIO.
    - UNIQUE para evitar que un propietario sea actual de más de una farmacia.

Observación:

La obligatoriedad estricta del lado PROPIETARIO en el modelo conceptual se flexibiliza en el lógico para permitir conservar propietarios históricos que ya no sean propietarios actuales. La regla de propietario actual se validará en procesos de negocio cuando corresponda registrar un propietario como actual.

### 2.4. Relaciones M:N

Cada relación M:N se transforma en una relación asociativa.

Aplicación:

- VENDE se transforma en FARMACIA_MEDICAMENTO.
- SE_COMPONE_DE se transforma en MEDICAMENTO_DROGA.

### 2.5. Relación recursiva 1:N opcional

La relación COMPLEMENTA se implementa con una FK autorreferenciada nullable en MEDICAMENTO.

Interpretación:

- Un medicamento complementador puede complementar varios medicamentos.
- Un medicamento complementado puede ser complementado por cero o un medicamento.

Implementación:

- MEDICAMENTO.id_medicamento_complementador referencia MEDICAMENTO.id_medicamento.
- Es nullable.
- Se agrega CHECK para impedir que un medicamento se complemente a sí mismo.

### 2.6. Relaciones históricas conceptuales

Las relaciones históricas del Chen se materializan como tablas históricas:

- TUVO_PROPIETARIO se transforma en HISTORICO_TITULARIDAD_FARMACIA.
- HISTORIZA_PRECIO se transforma en HISTORICO_PRECIO_MEDICAMENTO.

La estrategia utilizada conserva el dato actual para consulta rápida y mantiene el histórico para trazabilidad. Esto sigue el patrón en el cual la entidad principal o asociativa conserva el estado/dato actual, mientras la tabla histórica almacena la secuencia temporal de cambios.

## 3. Catálogos y tablas históricas resultantes

### 3.1. Catálogos

| Relación lógica | Tipo | Justificación |
|---|---|---|
| CIUDAD | Catálogo geográfico | Normaliza ciudad y provincia. |
| DROGA | Catálogo farmacológico | Normaliza drogas/principios activos. |
| MEDICAMENTO | Catálogo maestro operativo | Referencia medicamentos vendidos, compuestos y complementarios. |

### 3.2. Tablas maestras

| Relación lógica | Tipo | Justificación |
|---|---|---|
| FARMACIA | Maestra | Representa farmacias registradas. |
| PROPIETARIO | Maestra | Representa personas propietarias actuales o históricas. |

### 3.3. Tablas asociativas

| Relación lógica | Proviene de | Justificación |
|---|---|---|
| FARMACIA_MEDICAMENTO | VENDE | Resuelve M:N y almacena precio actual. |
| MEDICAMENTO_DROGA | SE_COMPONE_DE | Resuelve M:N entre medicamento y droga. |

### 3.4. Tablas históricas

| Relación lógica | Proviene de | Justificación |
|---|---|---|
| HISTORICO_TITULARIDAD_FARMACIA | TUVO_PROPIETARIO | Conserva cambios de propietario. |
| HISTORICO_PRECIO_MEDICAMENTO | HISTORIZA_PRECIO | Conserva cambios de precio por farmacia-medicamento. |

## 4. Modelo relacional resultante

## 4.1. CIUDAD

Relación:

CIUDAD(
  id_ciudad PK,
  nombre_ciudad,
  provincia,
  cantidad_habitantes,
  superficie
)

Tipo:

- Catálogo.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_ciudad | INTEGER | No | PK |
| nombre_ciudad | VARCHAR(100) | No | UNIQUE compuesto con provincia |
| provincia | VARCHAR(100) | No | UNIQUE compuesto con nombre_ciudad |
| cantidad_habitantes | INTEGER | No | CHECK cantidad_habitantes >= 0 |
| superficie | NUMERIC(12,2) | No | CHECK superficie > 0 |

Restricciones:

- PK(id_ciudad).
- UNIQUE(nombre_ciudad, provincia).
- CHECK(cantidad_habitantes >= 0).
- CHECK(superficie > 0).

Decisión lógica:

Aunque el conceptual identifica CIUDAD por nombre_ciudad + provincia, se introduce id_ciudad como clave primaria artificial para simplificar referencias desde otras tablas. La clave natural se conserva mediante UNIQUE(nombre_ciudad, provincia).

## 4.2. PROPIETARIO

Relación:

PROPIETARIO(
  id_propietario PK,
  dni,
  nombre_propietario,
  calle,
  numero,
  codigo_postal,
  id_ciudad_domicilio FK
)

Tipo:

- Maestra.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_propietario | INTEGER | No | PK |
| dni | VARCHAR(20) | No | UNIQUE |
| nombre_propietario | VARCHAR(150) | No |  |
| calle | VARCHAR(150) | No |  |
| numero | VARCHAR(20) | No |  |
| codigo_postal | VARCHAR(20) | No |  |
| id_ciudad_domicilio | INTEGER | No | FK a CIUDAD |

Restricciones:

- PK(id_propietario).
- UNIQUE(dni).
- FK(id_ciudad_domicilio) REFERENCES CIUDAD(id_ciudad).

Decisión lógica:

El domicilio compuesto del conceptual se transforma en atributos atómicos. La ciudad del domicilio se referencia al catálogo CIUDAD para evitar texto libre.

## 4.3. FARMACIA

Relación:

FARMACIA(
  id_farmacia PK,
  nombre_farmacia,
  calle,
  numero,
  codigo_postal,
  id_ciudad FK,
  id_propietario_actual FK UNIQUE NULL
)

Tipo:

- Maestra.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_farmacia | INTEGER | No | PK |
| nombre_farmacia | VARCHAR(150) | No | UNIQUE |
| calle | VARCHAR(150) | No |  |
| numero | VARCHAR(20) | No |  |
| codigo_postal | VARCHAR(20) | No |  |
| id_ciudad | INTEGER | No | FK a CIUDAD |
| id_propietario_actual | INTEGER | Sí | FK a PROPIETARIO, UNIQUE |

Restricciones:

- PK(id_farmacia).
- UNIQUE(nombre_farmacia).
- FK(id_ciudad) REFERENCES CIUDAD(id_ciudad).
- FK(id_propietario_actual) REFERENCES PROPIETARIO(id_propietario).
- UNIQUE(id_propietario_actual).

Cardinalidad implementada:

- Cada FARMACIA pertenece obligatoriamente a una CIUDAD.
- Una CIUDAD puede tener muchas FARMACIAS.
- Una FARMACIA puede tener cero o un PROPIETARIO actual.
- Un PROPIETARIO puede ser propietario actual de máximo una FARMACIA.

Decisión lógica:

La FK nullable id_propietario_actual permite farmacias sin propietario. La restricción UNIQUE sobre id_propietario_actual evita que un mismo propietario figure como actual en más de una farmacia.

## 4.4. MEDICAMENTO

Relación:

MEDICAMENTO(
  id_medicamento PK,
  nombre_comercial,
  id_medicamento_complementador FK NULL
)

Tipo:

- Catálogo maestro operativo.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_medicamento | INTEGER | No | PK |
| nombre_comercial | VARCHAR(150) | No |  |
| id_medicamento_complementador | INTEGER | Sí | FK autorreferenciada |

Restricciones:

- PK(id_medicamento).
- FK(id_medicamento_complementador) REFERENCES MEDICAMENTO(id_medicamento).
- CHECK(id_medicamento_complementador IS NULL OR id_medicamento_complementador <> id_medicamento).

Cardinalidad implementada:

- Un medicamento puede no ser complementado.
- Un medicamento puede ser complementado por máximo un medicamento.
- Un medicamento puede complementar a varios medicamentos.

Decisión lógica:

La relación recursiva COMPLEMENTA se implementa como FK autorreferenciada nullable en el medicamento complementado. Esto permite que un medicamento complementador sea referenciado por muchos medicamentos.

## 4.5. DROGA

Relación:

DROGA(
  id_droga PK,
  nombre_droga
)

Tipo:

- Catálogo farmacológico.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_droga | INTEGER | No | PK |
| nombre_droga | VARCHAR(150) | No | UNIQUE |

Restricciones:

- PK(id_droga).
- UNIQUE(nombre_droga).

Decisión lógica:

Aunque el conceptual usa nombre_droga como identificador, se introduce id_droga como clave primaria artificial. La unicidad del nombre se conserva con UNIQUE.

## 4.6. MEDICAMENTO_DROGA

Relación:

MEDICAMENTO_DROGA(
  id_medicamento PK/FK,
  id_droga PK/FK
)

Tipo:

- Asociativa.

Proviene de:

- SE_COMPONE_DE.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_medicamento | INTEGER | No | PK, FK a MEDICAMENTO |
| id_droga | INTEGER | No | PK, FK a DROGA |

Restricciones:

- PK(id_medicamento, id_droga).
- FK(id_medicamento) REFERENCES MEDICAMENTO(id_medicamento).
- FK(id_droga) REFERENCES DROGA(id_droga).

Cardinalidad implementada:

- Un medicamento puede tener varias drogas.
- Una droga puede estar asociada a varios medicamentos.

Regla adicional:

La obligatoriedad de que todo medicamento tenga al menos una droga no puede garantizarse únicamente con FK desde MEDICAMENTO_DROGA. Debe controlarse por proceso, transacción de alta o validación diferida.

## 4.7. FARMACIA_MEDICAMENTO

Relación:

FARMACIA_MEDICAMENTO(
  id_farmacia PK/FK,
  id_medicamento PK/FK,
  precio_actual
)

Tipo:

- Asociativa.
- Contiene dato actual.

Proviene de:

- VENDE.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_farmacia | INTEGER | No | PK, FK a FARMACIA |
| id_medicamento | INTEGER | No | PK, FK a MEDICAMENTO |
| precio_actual | NUMERIC(12,2) | No | CHECK precio_actual > 0 |

Restricciones:

- PK(id_farmacia, id_medicamento).
- FK(id_farmacia) REFERENCES FARMACIA(id_farmacia).
- FK(id_medicamento) REFERENCES MEDICAMENTO(id_medicamento).
- CHECK(precio_actual > 0).

Cardinalidad implementada:

- Una farmacia vende varios medicamentos.
- Un medicamento se vende en varias farmacias.
- El precio actual depende del par farmacia-medicamento.

Regla adicional:

La obligatoriedad mínima de que toda farmacia venda al menos un medicamento y todo medicamento se venda en al menos una farmacia requiere control transaccional o validación de carga, porque no se expresa solo con FK.

## 4.8. HISTORICO_TITULARIDAD_FARMACIA

Relación:

HISTORICO_TITULARIDAD_FARMACIA(
  id_hist_titularidad PK,
  id_farmacia FK,
  id_propietario FK,
  fecha_inicio_titularidad,
  fecha_fin_titularidad,
  motivo_cambio
)

Tipo:

- Histórica.

Proviene de:

- TUVO_PROPIETARIO.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_hist_titularidad | INTEGER | No | PK |
| id_farmacia | INTEGER | No | FK a FARMACIA |
| id_propietario | INTEGER | No | FK a PROPIETARIO |
| fecha_inicio_titularidad | TIMESTAMP | No |  |
| fecha_fin_titularidad | TIMESTAMP | Sí | Debe ser mayor que inicio si no es NULL |
| motivo_cambio | VARCHAR(255) | Sí |  |

Restricciones:

- PK(id_hist_titularidad).
- FK(id_farmacia) REFERENCES FARMACIA(id_farmacia).
- FK(id_propietario) REFERENCES PROPIETARIO(id_propietario).
- UNIQUE(id_farmacia, fecha_inicio_titularidad).
- CHECK(fecha_fin_titularidad IS NULL OR fecha_fin_titularidad > fecha_inicio_titularidad).

Semántica:

- fecha_fin_titularidad NULL indica titularidad vigente.
- fecha_fin_titularidad NOT NULL indica titularidad cerrada.

Reglas adicionales:

- Para una misma farmacia no debe existir más de una titularidad vigente.
- Para una misma farmacia no deben solaparse periodos de titularidad.
- El propietario actual en FARMACIA debe coincidir con el registro vigente del histórico cuando exista.
- Estas reglas requieren control mediante trigger, procedimiento transaccional o lógica de aplicación.

## 4.9. HISTORICO_PRECIO_MEDICAMENTO

Relación:

HISTORICO_PRECIO_MEDICAMENTO(
  id_hist_precio PK,
  id_farmacia FK,
  id_medicamento FK,
  precio,
  fecha_inicio_vigencia,
  fecha_fin_vigencia,
  motivo_cambio_precio
)

Tipo:

- Histórica.

Proviene de:

- HISTORIZA_PRECIO.

Atributos:

| Atributo | Tipo SQL estándar | Nulo | Restricciones |
|---|---|---:|---|
| id_hist_precio | INTEGER | No | PK |
| id_farmacia | INTEGER | No | FK compuesta a FARMACIA_MEDICAMENTO |
| id_medicamento | INTEGER | No | FK compuesta a FARMACIA_MEDICAMENTO |
| precio | NUMERIC(12,2) | No | CHECK precio > 0 |
| fecha_inicio_vigencia | TIMESTAMP | No |  |
| fecha_fin_vigencia | TIMESTAMP | Sí | Debe ser mayor que inicio si no es NULL |
| motivo_cambio_precio | VARCHAR(255) | Sí |  |

Restricciones:

- PK(id_hist_precio).
- FK(id_farmacia, id_medicamento) REFERENCES FARMACIA_MEDICAMENTO(id_farmacia, id_medicamento).
- UNIQUE(id_farmacia, id_medicamento, fecha_inicio_vigencia).
- CHECK(precio > 0).
- CHECK(fecha_fin_vigencia IS NULL OR fecha_fin_vigencia > fecha_inicio_vigencia).

Semántica:

- fecha_fin_vigencia NULL indica precio vigente.
- fecha_fin_vigencia NOT NULL indica precio reemplazado o cerrado.

Reglas adicionales:

- Para un mismo par farmacia-medicamento no debe existir más de un precio vigente.
- Para un mismo par farmacia-medicamento no deben solaparse periodos de precio.
- El precio_actual en FARMACIA_MEDICAMENTO debe coincidir con el registro vigente de HISTORICO_PRECIO_MEDICAMENTO.
- Estas reglas requieren trigger, procedimiento transaccional o lógica de aplicación.

## 5. Resumen compacto del esquema relacional

CIUDAD(
  id_ciudad PK,
  nombre_ciudad,
  provincia,
  cantidad_habitantes,
  superficie,
  UNIQUE(nombre_ciudad, provincia)
)

PROPIETARIO(
  id_propietario PK,
  dni UNIQUE,
  nombre_propietario,
  calle,
  numero,
  codigo_postal,
  id_ciudad_domicilio FK -> CIUDAD
)

FARMACIA(
  id_farmacia PK,
  nombre_farmacia UNIQUE,
  calle,
  numero,
  codigo_postal,
  id_ciudad FK -> CIUDAD,
  id_propietario_actual FK -> PROPIETARIO NULL UNIQUE
)

MEDICAMENTO(
  id_medicamento PK,
  nombre_comercial,
  id_medicamento_complementador FK -> MEDICAMENTO NULL
)

DROGA(
  id_droga PK,
  nombre_droga UNIQUE
)

MEDICAMENTO_DROGA(
  id_medicamento PK/FK -> MEDICAMENTO,
  id_droga PK/FK -> DROGA
)

FARMACIA_MEDICAMENTO(
  id_farmacia PK/FK -> FARMACIA,
  id_medicamento PK/FK -> MEDICAMENTO,
  precio_actual
)

HISTORICO_TITULARIDAD_FARMACIA(
  id_hist_titularidad PK,
  id_farmacia FK -> FARMACIA,
  id_propietario FK -> PROPIETARIO,
  fecha_inicio_titularidad,
  fecha_fin_titularidad,
  motivo_cambio
)

HISTORICO_PRECIO_MEDICAMENTO(
  id_hist_precio PK,
  id_farmacia FK -> FARMACIA_MEDICAMENTO,
  id_medicamento FK -> FARMACIA_MEDICAMENTO,
  precio,
  fecha_inicio_vigencia,
  fecha_fin_vigencia,
  motivo_cambio_precio
)

## 6. Reglas no completamente expresables con restricciones declarativas simples

Las siguientes reglas quedan documentadas para implementación física o lógica de aplicación:

| Regla | Motivo |
|---|---|
| Todo medicamento debe tener al menos una droga | FK no garantiza mínimo desde la tabla padre. |
| Toda farmacia debe vender al menos un medicamento | FK no garantiza mínimo desde la tabla padre. |
| Todo medicamento debe venderse en al menos una farmacia | FK no garantiza mínimo desde la tabla padre. |
| No debe existir más de un propietario vigente por farmacia | Requiere índice parcial, trigger o procedimiento. |
| No deben solaparse titularidades por farmacia | Requiere validación temporal. |
| No debe existir más de un precio vigente por farmacia-medicamento | Requiere índice parcial, trigger o procedimiento. |
| No deben solaparse precios por farmacia-medicamento | Requiere validación temporal. |
| precio_actual debe coincidir con histórico vigente | Requiere transacción atómica o trigger. |
| id_propietario_actual debe coincidir con titularidad vigente | Requiere transacción atómica o trigger. |
| Evitar ciclos complejos en COMPLEMENTA | El CHECK solo impide autorreferencia directa. |

## 7. Decisiones para Oracle 19c

En el DDL físico para Oracle 19c se mapearán los tipos SQL estándar así:

| Tipo lógico SQL estándar | Tipo físico Oracle 19c |
|---|---|
| INTEGER | NUMBER(10) |
| VARCHAR(n) | VARCHAR2(n) |
| NUMERIC(p,s) | NUMBER(p,s) |
| TIMESTAMP | TIMESTAMP |

Las claves artificiales se implementarán mediante GENERATED BY DEFAULT AS IDENTITY cuando corresponda.

## 8. Validación contra el modelo conceptual

| Elemento Chen | Transformación lógica |
|---|---|
| CIUDAD | Tabla CIUDAD |
| FARMACIA | Tabla FARMACIA |
| PROPIETARIO | Tabla PROPIETARIO |
| MEDICAMENTO | Tabla MEDICAMENTO |
| DROGA | Tabla DROGA |
| SE_UBICA_EN | FK FARMACIA.id_ciudad |
| TIENE_PROPIETARIO_ACTUAL | FK FARMACIA.id_propietario_actual UNIQUE NULL |
| VENDE | Tabla FARMACIA_MEDICAMENTO |
| SE_COMPONE_DE | Tabla MEDICAMENTO_DROGA |
| COMPLEMENTA | FK autorreferenciada MEDICAMENTO.id_medicamento_complementador |
| TUVO_PROPIETARIO | Tabla HISTORICO_TITULARIDAD_FARMACIA |
| HISTORIZA_PRECIO | Tabla HISTORICO_PRECIO_MEDICAMENTO |
