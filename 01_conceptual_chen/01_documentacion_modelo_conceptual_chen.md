# Documentación del modelo conceptual Chen
## Sistema de registro de farmacias

## 1. Archivo del modelo conceptual

El modelo conceptual ER en notación Chen se encuentra en:

01_conceptual_chen/modelo_conceptual_chen_farmacias.drawio

La evidencia visual exportada se encuentra en:

01_conceptual_chen/modelo_conceptual_chen_farmacias.png
01_conceptual_chen/modelo_conceptual_chen_farmacias.pdf

## 2. Criterios de notación Chen utilizados

El diagrama utiliza las siguientes convenciones visuales:

| Elemento conceptual | Representación Chen |
|---|---|
| Entidad fuerte | Rectángulo |
| Relación | Rombo |
| Atributo | Elipse |
| Atributo compuesto | Elipse principal conectada a subatributos |
| Identificador | Atributo subrayado |
| Relación recursiva | Rombo conectado dos veces a la misma entidad, indicando roles |
| Participación total | Línea doble entre entidad y relación |
| Participación parcial | Línea simple entre entidad y relación |
| Cardinalidad | Notación min,max junto al conector |

No se utilizan entidades débiles porque ninguna entidad del enunciado depende de otra para obtener su identidad conceptual.

## 3. Entidades del modelo conceptual

### 3.1. CIUDAD

Tipo:

- Entidad fuerte.
- Catálogo geográfico.

Atributos:

- nombre_ciudad.
- provincia.
- cantidad_habitantes.
- superficie.

Identificador conceptual:

- nombre_ciudad + provincia.

Justificación:

Una ciudad se identifica por su nombre y provincia. Se modela como catálogo porque es una entidad de referencia para ubicar farmacias y evitar repetición textual inconsistente.

### 3.2. FARMACIA

Tipo:

- Entidad fuerte.
- Entidad maestra principal.

Atributos:

- nombre_farmacia.
- domicilio_farmacia:
  - calle.
  - numero.
  - codigo_postal.

Identificador conceptual:

- nombre_farmacia.

Justificación:

El enunciado indica que el nombre de la farmacia es único en todo el sistema. La farmacia es una entidad principal porque participa en ubicación, propiedad, venta de medicamentos, titularidad histórica y precio histórico.

### 3.3. PROPIETARIO

Tipo:

- Entidad fuerte.
- Entidad maestra.

Atributos:

- dni.
- nombre_propietario.
- domicilio_propietario:
  - calle.
  - numero.
  - codigo_postal.
  - ciudad_domicilio.

Identificador conceptual:

- dni.

Justificación:

El DNI identifica de forma única al propietario. Se mantiene como entidad independiente porque tiene identidad propia y participa tanto en la relación de propietario actual como en el histórico de titularidad.

### 3.4. MEDICAMENTO

Tipo:

- Entidad fuerte.
- Catálogo maestro operativo.

Atributos:

- id_medicamento.
- nombre_comercial.

Identificador conceptual:

- id_medicamento.

Justificación:

El medicamento tiene identificador único, se vende en varias farmacias, se compone de drogas y participa en una relación recursiva de complementariedad.

### 3.5. DROGA

Tipo:

- Entidad fuerte.
- Catálogo farmacológico.

Atributos:

- nombre_droga.

Identificador conceptual:

- nombre_droga.

Justificación:

Las drogas que componen medicamentos se modelan como entidad para evitar atributos multivaluados o listas textuales dentro de MEDICAMENTO.

## 4. Relaciones del modelo conceptual

### 4.1. SE_UBICA_EN

Entidades:

- FARMACIA.
- CIUDAD.

Semántica:

Cada farmacia se ubica en una sola ciudad. Una ciudad puede tener varias farmacias.

Cardinalidad:

- FARMACIA: (1,1).
- CIUDAD: (0,N).

Participación:

- FARMACIA: total.
- CIUDAD: parcial.

Justificación:

Toda farmacia debe estar ubicada en una ciudad. Una ciudad, como catálogo, puede estar registrada aunque aún no tenga farmacias asociadas.

### 4.2. TIENE_PROPIETARIO_ACTUAL

Entidades:

- FARMACIA.
- PROPIETARIO.

Semántica:

Una farmacia puede tener un propietario actual, pero también puede no tener propietario. Cada propietario tiene solamente una farmacia actual.

Cardinalidad:

- FARMACIA: (0,1).
- PROPIETARIO: (1,1).

Participación:

- FARMACIA: parcial.
- PROPIETARIO: total.

Justificación:

El enunciado permite farmacias sin propietario, pero restringe que cada propietario tenga solo una farmacia.

### 4.3. TUVO_PROPIETARIO

Entidades:

- FARMACIA.
- PROPIETARIO.

Tipo:

- Relación histórica conceptual.

Atributos de la relación:

- fecha_inicio_titularidad.
- fecha_fin_titularidad.
- motivo_cambio.

Semántica:

Permite registrar conceptualmente los propietarios que tuvo una farmacia a lo largo del tiempo.

Cardinalidad:

- FARMACIA: (0,N).
- PROPIETARIO: (0,N).

Justificación:

La relación conserva la trazabilidad de titularidad. En el modelo lógico se materializará como tabla histórica.

### 4.4. VENDE

Entidades:

- FARMACIA.
- MEDICAMENTO.

Tipo:

- Relación M:N con atributo propio.

Atributos de la relación:

- precio_actual.

Semántica:

Una farmacia vende varios medicamentos y un medicamento se vende en varias farmacias. El precio actual depende del par farmacia-medicamento.

Cardinalidad:

- FARMACIA: (1,N).
- MEDICAMENTO: (1,N).

Participación:

- FARMACIA: total.
- MEDICAMENTO: total.

Justificación:

El precio no es atributo exclusivo de FARMACIA ni de MEDICAMENTO. Depende de la relación de venta entre ambos.

### 4.5. HISTORIZA_PRECIO

Entidades:

- FARMACIA.
- MEDICAMENTO.

Tipo:

- Relación histórica conceptual.

Atributos de la relación:

- precio.
- fecha_inicio_vigencia.
- fecha_fin_vigencia.
- motivo_cambio_precio.

Semántica:

Permite registrar conceptualmente la variación temporal del precio de un medicamento en una farmacia.

Cardinalidad:

- FARMACIA: (0,N).
- MEDICAMENTO: (0,N).

Justificación:

Guardar solo el precio actual impediría reconstruir precios anteriores. En el modelo lógico se materializará como tabla histórica.

### 4.6. SE_COMPONE_DE

Entidades:

- MEDICAMENTO.
- DROGA.

Tipo:

- Relación M:N.

Semántica:

Un medicamento se compone de una o varias drogas. Una droga puede formar parte de varios medicamentos.

Cardinalidad:

- MEDICAMENTO: (1,N).
- DROGA: (0,N).

Participación:

- MEDICAMENTO: total.
- DROGA: parcial.

Justificación:

Todo medicamento debe registrar su composición. Una droga puede existir como catálogo aunque todavía no esté asociada a medicamentos.

### 4.7. COMPLEMENTA

Entidad:

- MEDICAMENTO.

Tipo:

- Relación recursiva.

Roles:

- medicamento_complementador.
- medicamento_complementado.

Semántica:

Un medicamento puede complementar a otros medicamentos. Cada medicamento puede ser complementado por un solo medicamento.

Cardinalidad:

- Rol complementador: (0,N).
- Rol complementado: (0,1).

Participación:

- Parcial en ambos roles.

Restricciones semánticas:

- Un medicamento no debe complementarse a sí mismo.
- La complementariedad no se interpreta como simétrica.

## 5. Catálogos en el modelo conceptual

| Catálogo | Motivo |
|---|---|
| CIUDAD | Normaliza ciudades y provincias. |
| DROGA | Normaliza principios activos o drogas. |
| MEDICAMENTO | Catálogo maestro operativo de productos medicinales. |

## 6. Históricos en el modelo conceptual

En el modelo conceptual Chen, los históricos se representan como relaciones con atributos temporales, no como tablas físicas.

| Histórico conceptual | Relación Chen | Se materializará en lógico como |
|---|---|---|
| Histórico de titularidad | TUVO_PROPIETARIO | Tabla histórica de titularidad |
| Histórico de precios | HISTORIZA_PRECIO | Tabla histórica de precios |

## 7. Entidades débiles

No se identifican entidades débiles en el modelo conceptual.

Motivo:

- CIUDAD tiene identificador compuesto propio.
- FARMACIA tiene nombre único.
- PROPIETARIO tiene DNI único.
- MEDICAMENTO tiene id único.
- DROGA se maneja como catálogo con identificador propio.
- Las relaciones M:N e históricas se transformarán luego en tablas durante el diseño lógico, pero no son entidades débiles conceptuales.

## 8. Generalización y especialización

No se aplica generalización/especialización.

Motivo:

El enunciado no presenta supertipos ni subtipos con atributos diferenciados. Las entidades identificadas representan conceptos distintos del dominio, no especializaciones de una entidad superior común.

## 9. Restricciones conceptuales relevantes

RC-01. Una farmacia debe estar ubicada en exactamente una ciudad.

RC-02. Una farmacia puede no tener propietario actual.

RC-03. Un propietario tiene exactamente una farmacia actual.

RC-04. El precio actual depende del par farmacia-medicamento.

RC-05. Los precios anteriores deben conservarse en el histórico lógico.

RC-06. Las titularidades anteriores deben conservarse en el histórico lógico.

RC-07. Un medicamento debe estar compuesto por una o varias drogas.

RC-08. Un medicamento no debe complementarse a sí mismo.

RC-09. La relación COMPLEMENTA no es simétrica.

RC-10. Cada medicamento puede ser complementado por como máximo un medicamento.

## 10. Preparación para el diseño lógico

En el siguiente paso se transformará el modelo conceptual en modelo relacional.

Transformaciones esperadas:

- CIUDAD se convertirá en relación base o catálogo.
- FARMACIA se convertirá en relación base.
- PROPIETARIO se convertirá en relación base.
- MEDICAMENTO se convertirá en relación base o catálogo maestro.
- DROGA se convertirá en relación base o catálogo.
- SE_UBICA_EN se resolverá mediante referencia desde FARMACIA hacia CIUDAD.
- TIENE_PROPIETARIO_ACTUAL se resolverá como relación 1:1 opcional/obligatoria.
- VENDE se convertirá en tabla asociativa.
- SE_COMPONE_DE se convertirá en tabla asociativa.
- COMPLEMENTA se resolverá como relación recursiva.
- TUVO_PROPIETARIO se convertirá en tabla histórica.
- HISTORIZA_PRECIO se convertirá en tabla histórica.
