# Identificación de catálogos, históricos y estados
## Sistema de registro de farmacias

## 1. Objetivo

Identificar formalmente:

- Entidades catálogo.
- Entidades maestras.
- Tablas asociativas.
- Tablas históricas.
- Diagramas de estado aplicables a catálogos e históricos.

La separación entre catálogos e históricos permite mantener integridad referencial, normalización, trazabilidad y auditoría temporal.

## 2. Clasificación general de entidades/tablas

| Tabla | Clasificación | Motivo |
|---|---|---|
| CIUDAD | Catálogo geográfico | Normaliza ciudad y provincia. |
| DROGA | Catálogo farmacológico | Normaliza drogas o principios activos. |
| MEDICAMENTO | Catálogo maestro operativo | Es referencia de productos medicinales vendidos, compuestos y complementarios. |
| FARMACIA | Maestra | Representa farmacias concretas registradas. |
| PROPIETARIO | Maestra | Representa personas propietarias actuales o históricas. |
| FARMACIA_MEDICAMENTO | Asociativa con dato actual | Materializa VENDE y almacena precio_actual. |
| MEDICAMENTO_DROGA | Asociativa | Materializa la composición M:N entre medicamento y droga. |
| HISTORICO_TITULARIDAD_FARMACIA | Histórica | Conserva la secuencia de propietarios por farmacia. |
| HISTORICO_PRECIO_MEDICAMENTO | Histórica | Conserva la secuencia de precios por farmacia-medicamento. |

## 3. Catálogos identificados

### 3.1. CIUDAD

Tipo:

- Catálogo geográfico.

Atributos principales:

- id_ciudad.
- nombre_ciudad.
- provincia.
- cantidad_habitantes.
- superficie.

Justificación:

CIUDAD normaliza nombres de ciudades y provincias, evitando duplicidad e inconsistencias. Aunque el conceptual reconoce la clave natural nombre_ciudad + provincia, el modelo lógico usa id_ciudad como clave técnica y conserva la unicidad natural.

Estado lógico del catálogo:

- Activo.
- Inactivo.

Observación:

El modelo no incluye una columna estado_ciudad porque el enunciado no exige bajas lógicas de catálogos. Sin embargo, el diagrama de estado documenta el ciclo administrativo esperado de un catálogo.

### 3.2. DROGA

Tipo:

- Catálogo farmacológico.

Atributos principales:

- id_droga.
- nombre_droga.

Justificación:

DROGA evita representar las drogas de un medicamento como una lista textual multivaluada. Permite que una misma droga sea reutilizada por varios medicamentos.

Estado lógico del catálogo:

- Activo.
- Inactivo.

### 3.3. MEDICAMENTO

Tipo:

- Catálogo maestro operativo.

Atributos principales:

- id_medicamento.
- nombre_comercial.
- id_medicamento_complementador.

Justificación:

MEDICAMENTO se trata como catálogo maestro operativo porque es una referencia reutilizada por FARMACIA_MEDICAMENTO, MEDICAMENTO_DROGA y la relación recursiva COMPLEMENTA.

Estado lógico del catálogo:

- Registrado.
- Activo.
- Suspendido.
- Descontinuado.

Observación:

El enunciado no exige almacenar estado del medicamento. El diagrama de estado se incluye para describir el ciclo de vida administrativo del catálogo maestro.

## 4. Históricos identificados

### 4.1. HISTORICO_TITULARIDAD_FARMACIA

Tipo:

- Histórico de titularidad.

Proviene de:

- Relación conceptual TUVO_PROPIETARIO.

Atributos temporales:

- fecha_inicio_titularidad.
- fecha_fin_titularidad.
- motivo_cambio.

Semántica:

Cada fila representa un periodo durante el cual un propietario fue titular de una farmacia.

Estados derivados:

- Vigente: fecha_fin_titularidad IS NULL.
- Cerrado: fecha_fin_titularidad IS NOT NULL.
- Rectificado: estado documental cuando se corrige un registro por error administrativo, si la organización decide implementar auditoría de correcciones.

Reglas:

- Una farmacia no debe tener más de una titularidad vigente.
- Los periodos de titularidad de una misma farmacia no deben solaparse.
- El propietario actual registrado en FARMACIA debe coincidir con la titularidad vigente.

### 4.2. HISTORICO_PRECIO_MEDICAMENTO

Tipo:

- Histórico de precios.

Proviene de:

- Relación conceptual HISTORIZA_PRECIO.

Depende de:

- FARMACIA_MEDICAMENTO.

Atributos temporales:

- precio.
- fecha_inicio_vigencia.
- fecha_fin_vigencia.
- motivo_cambio_precio.

Semántica:

Cada fila representa un periodo de vigencia de un precio para un par farmacia-medicamento.

Estados derivados:

- Vigente: fecha_fin_vigencia IS NULL.
- Cerrado/Reemplazado: fecha_fin_vigencia IS NOT NULL.
- Rectificado: estado documental cuando se corrige un registro por error administrativo, si se implementa auditoría de correcciones.

Reglas:

- Un par farmacia-medicamento no debe tener más de un precio vigente.
- Los periodos de precio no deben solaparse para el mismo par.
- precio_actual en FARMACIA_MEDICAMENTO debe coincidir con el precio vigente del histórico.

## 5. Diagramas de estado incluidos

Se documentan cuatro diagramas:

1. Estado general de catálogos simples:
   - CIUDAD.
   - DROGA.

2. Estado del catálogo maestro MEDICAMENTO.

3. Estado del histórico de titularidad.

4. Estado del histórico de precios.

## 6. Relación entre dato actual e histórico

El diseño usa un enfoque dual:

- El dato actual se conserva en una tabla principal o asociativa para consultas rápidas.
- La secuencia temporal se conserva en una tabla histórica.

Aplicación:

| Dato actual | Histórico asociado |
|---|---|
| FARMACIA.id_propietario_actual | HISTORICO_TITULARIDAD_FARMACIA |
| FARMACIA_MEDICAMENTO.precio_actual | HISTORICO_PRECIO_MEDICAMENTO |

Este enfoque permite consultar rápidamente el estado actual y, al mismo tiempo, reconstruir la historia completa de cambios.

## 7. Reglas de implementación posterior

Las siguientes reglas se implementarán en el diseño físico mediante restricciones, triggers, procedimientos o lógica transaccional:

- Cerrar el registro histórico vigente antes de insertar uno nuevo.
- Insertar el nuevo histórico.
- Actualizar el dato actual correspondiente.
- Impedir más de un registro vigente por entidad o par.
- Impedir solapamiento de periodos.
- Mantener consistencia entre dato actual e histórico vigente.
