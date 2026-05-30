# Relaciones del modelo lógico Crow's Foot

## 1. CIUDAD - FARMACIA

Relación:
- CIUDAD 1:N FARMACIA.

Implementación:
- FARMACIA.id_ciudad NOT NULL FK -> CIUDAD.id_ciudad.

Cardinalidad:
- Una CIUDAD puede tener cero o muchas FARMACIAS.
- Una FARMACIA debe pertenecer a exactamente una CIUDAD.

Crow's Foot:
- CIUDAD: opcional muchos hacia FARMACIA.
- FARMACIA: obligatorio uno hacia CIUDAD.

Tipo:
- No identificativa, porque id_ciudad no forma parte de la PK de FARMACIA.

## 2. CIUDAD - PROPIETARIO

Relación:
- CIUDAD 1:N PROPIETARIO, para ciudad de domicilio.

Implementación:
- PROPIETARIO.id_ciudad_domicilio NOT NULL FK -> CIUDAD.id_ciudad.

Cardinalidad:
- Una CIUDAD puede aparecer como domicilio de cero o muchos PROPIETARIOS.
- Un PROPIETARIO debe tener exactamente una ciudad de domicilio.

Tipo:
- No identificativa.

## 3. PROPIETARIO - FARMACIA

Relación:
- PROPIETARIO 1:0..1 FARMACIA, como propietario actual.

Implementación:
- FARMACIA.id_propietario_actual NULL FK -> PROPIETARIO.id_propietario.
- FARMACIA.id_propietario_actual UNIQUE.

Cardinalidad:
- Una FARMACIA puede tener cero o un PROPIETARIO actual.
- Un PROPIETARIO puede figurar como propietario actual de cero o una FARMACIA en el modelo lógico, para permitir propietarios históricos no vigentes.

Tipo:
- No identificativa.
- Opcional desde FARMACIA.

Nota:
- La regla conceptual indica que un propietario tiene una farmacia cuando es propietario actual. En el modelo lógico se permite conservar propietarios históricos aunque no sean actuales.

## 4. FARMACIA - FARMACIA_MEDICAMENTO

Relación:
- FARMACIA 1:N FARMACIA_MEDICAMENTO.

Implementación:
- FARMACIA_MEDICAMENTO.id_farmacia PK/FK -> FARMACIA.id_farmacia.

Cardinalidad:
- Una FARMACIA puede tener una o muchas ventas de medicamentos según la regla de negocio.
- Cada FARMACIA_MEDICAMENTO pertenece a exactamente una FARMACIA.

Tipo:
- Identificativa, porque id_farmacia forma parte de la PK de FARMACIA_MEDICAMENTO.

## 5. MEDICAMENTO - FARMACIA_MEDICAMENTO

Relación:
- MEDICAMENTO 1:N FARMACIA_MEDICAMENTO.

Implementación:
- FARMACIA_MEDICAMENTO.id_medicamento PK/FK -> MEDICAMENTO.id_medicamento.

Cardinalidad:
- Un MEDICAMENTO puede venderse en una o muchas farmacias según la regla de negocio.
- Cada FARMACIA_MEDICAMENTO corresponde a exactamente un MEDICAMENTO.

Tipo:
- Identificativa, porque id_medicamento forma parte de la PK de FARMACIA_MEDICAMENTO.

## 6. MEDICAMENTO - MEDICAMENTO_DROGA

Relación:
- MEDICAMENTO 1:N MEDICAMENTO_DROGA.

Implementación:
- MEDICAMENTO_DROGA.id_medicamento PK/FK -> MEDICAMENTO.id_medicamento.

Cardinalidad:
- Un MEDICAMENTO debe tener una o muchas drogas según la regla de negocio.
- Cada MEDICAMENTO_DROGA corresponde a exactamente un MEDICAMENTO.

Tipo:
- Identificativa.

## 7. DROGA - MEDICAMENTO_DROGA

Relación:
- DROGA 1:N MEDICAMENTO_DROGA.

Implementación:
- MEDICAMENTO_DROGA.id_droga PK/FK -> DROGA.id_droga.

Cardinalidad:
- Una DROGA puede estar asociada a cero o muchos medicamentos.
- Cada MEDICAMENTO_DROGA corresponde a exactamente una DROGA.

Tipo:
- Identificativa.

## 8. MEDICAMENTO - MEDICAMENTO

Relación:
- Relación recursiva COMPLEMENTA.

Implementación:
- MEDICAMENTO.id_medicamento_complementador NULL FK -> MEDICAMENTO.id_medicamento.

Cardinalidad:
- Un MEDICAMENTO puede complementar a cero o muchos MEDICAMENTOS.
- Un MEDICAMENTO puede ser complementado por cero o un MEDICAMENTO.

Tipo:
- No identificativa.
- Opcional.

Restricción:
- id_medicamento_complementador no puede ser igual a id_medicamento.

## 9. FARMACIA - HISTORICO_TITULARIDAD_FARMACIA

Relación:
- FARMACIA 1:N HISTORICO_TITULARIDAD_FARMACIA.

Implementación:
- HISTORICO_TITULARIDAD_FARMACIA.id_farmacia NOT NULL FK -> FARMACIA.id_farmacia.

Cardinalidad:
- Una FARMACIA puede tener cero o muchos registros históricos de titularidad.
- Cada registro histórico pertenece a exactamente una FARMACIA.

Tipo:
- No identificativa, porque id_farmacia no forma parte de la PK del histórico.

## 10. PROPIETARIO - HISTORICO_TITULARIDAD_FARMACIA

Relación:
- PROPIETARIO 1:N HISTORICO_TITULARIDAD_FARMACIA.

Implementación:
- HISTORICO_TITULARIDAD_FARMACIA.id_propietario NOT NULL FK -> PROPIETARIO.id_propietario.

Cardinalidad:
- Un PROPIETARIO puede aparecer en cero o muchos registros históricos.
- Cada registro histórico corresponde a exactamente un PROPIETARIO.

Tipo:
- No identificativa.

## 11. FARMACIA_MEDICAMENTO - HISTORICO_PRECIO_MEDICAMENTO

Relación:
- FARMACIA_MEDICAMENTO 1:N HISTORICO_PRECIO_MEDICAMENTO.

Implementación:
- HISTORICO_PRECIO_MEDICAMENTO.(id_farmacia, id_medicamento)
  FK -> FARMACIA_MEDICAMENTO.(id_farmacia, id_medicamento).

Cardinalidad:
- Un par FARMACIA_MEDICAMENTO puede tener cero o muchos registros históricos de precio.
- Cada registro histórico de precio pertenece a exactamente un par FARMACIA_MEDICAMENTO.

Tipo:
- No identificativa, porque la FK no forma parte de la PK del histórico.

