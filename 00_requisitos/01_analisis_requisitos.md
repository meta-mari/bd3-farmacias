# Análisis de requisitos
## Sistema de registro de farmacias

## 1. Objetivo del sistema

Diseñar una base de datos para registrar farmacias ubicadas en ciudades del país, sus propietarios, los medicamentos que venden, las drogas que componen dichos medicamentos, los precios de venta por farmacia y las relaciones de complementariedad entre medicamentos.

El diseño debe incluir:

- Modelo conceptual ER en notación Chen.
- Transformación a modelo relacional.
- Modelo lógico en notación Crow's Foot.
- Cardinalidades.
- Valores opcionales y requeridos.
- Tipos de datos usando estándar SQL.
- Identificación de catálogos.
- Identificación de históricos.
- Diagramas de estado para los elementos que correspondan.

## 2. Alcance del análisis

Este documento pertenece a la etapa conceptual y de análisis de requisitos.

Por tanto, en este documento:

- No se definen tablas físicas.
- No se definen claves foráneas.
- No se definen tipos SQL.
- No se definen índices.
- No se definen restricciones propias de Oracle.
- No se resuelven todavía las relaciones M:N como tablas intermedias.

El modelo conceptual aceptado está en:

01_conceptual_chen/modelo_conceptual_chen_farmacias.drawio

## 3. Entidades conceptuales identificadas

### 3.1. CIUDAD

Representa una ciudad del país.

Atributos conceptuales:

- nombre_ciudad.
- provincia.
- cantidad_habitantes.
- superficie.

Identificación conceptual:

- Una ciudad se identifica por la combinación de nombre_ciudad y provincia.

Clasificación:

- Catálogo geográfico.

Justificación:

- El enunciado indica que cada ciudad se identifica con el nombre y la provincia.
- La ciudad es referenciada por las farmacias.
- Es un dato de referencia que evita repetir texto libre de ciudad y provincia.

### 3.2. FARMACIA

Representa una farmacia registrada en el sistema.

Atributos conceptuales:

- nombre_farmacia.
- domicilio_farmacia, compuesto por:
  - calle.
  - numero.
  - codigo_postal.

Identificación conceptual:

- nombre_farmacia es único en todo el sistema.

Clasificación:

- Entidad maestra del sistema.

Justificación:

- Cada farmacia es una unidad concreta registrada.
- Se ubica en una ciudad.
- Puede tener propietario actual.
- Vende medicamentos.
- Participa en históricos de precio y titularidad.

### 3.3. PROPIETARIO

Representa a la persona propietaria de una farmacia.

Atributos conceptuales:

- dni.
- nombre_propietario.
- domicilio_propietario, compuesto por:
  - calle.
  - numero.
  - codigo_postal.
  - ciudad_domicilio.

Identificación conceptual:

- dni es único.

Clasificación:

- Entidad maestra.

Justificación:

- El propietario tiene identidad propia mediante DNI.
- Una farmacia puede no tener propietario.
- Cada propietario tiene solamente una farmacia actual.
- El propietario puede aparecer en el histórico de titularidad de farmacias.

### 3.4. MEDICAMENTO

Representa un medicamento que puede ser vendido por farmacias.

Atributos conceptuales:

- id_medicamento.
- nombre_comercial.

Identificación conceptual:

- id_medicamento es único.

Clasificación:

- Catálogo maestro operativo.

Justificación:

- El medicamento es una entidad de referencia para la venta, composición por drogas y complementariedad.
- No representa un evento, sino un producto registrable y reutilizable por múltiples farmacias.

### 3.5. DROGA

Representa una droga o principio activo que compone medicamentos.

Atributos conceptuales:

- nombre_droga.

Identificación conceptual:

- nombre_droga.

Clasificación:

- Catálogo farmacológico.

Justificación:

- El enunciado indica que se deben conocer las drogas de las cuales se compone cada medicamento.
- Las drogas deben modelarse como entidad para evitar almacenar una lista textual multivaluada dentro de MEDICAMENTO.
- Una droga puede participar en la composición de varios medicamentos.

## 4. Relaciones conceptuales identificadas

### 4.1. SE_UBICA_EN

Entidades participantes:

- FARMACIA.
- CIUDAD.

Semántica:

- Cada farmacia se ubica en una sola ciudad.
- Una ciudad puede tener varias farmacias.

Cardinalidad conceptual:

- FARMACIA: mínimo 1, máximo 1.
- CIUDAD: mínimo 0, máximo N.

Participación:

- FARMACIA tiene participación total.
- CIUDAD tiene participación parcial.

Justificación:

- Toda farmacia registrada debe estar ubicada en una ciudad.
- Al tratar CIUDAD como catálogo, puede existir una ciudad registrada aunque todavía no tenga farmacias asociadas.

### 4.2. TIENE_PROPIETARIO_ACTUAL

Entidades participantes:

- FARMACIA.
- PROPIETARIO.

Semántica:

- Una farmacia puede tener propietario actual.
- Una farmacia puede no tener propietario.
- Cada propietario tiene solamente una farmacia actual.

Cardinalidad conceptual:

- FARMACIA: mínimo 0, máximo 1.
- PROPIETARIO: mínimo 1, máximo 1.

Participación:

- FARMACIA tiene participación parcial.
- PROPIETARIO tiene participación total.

Justificación:

- El enunciado aclara que puede haber farmacias sin propietario.
- El enunciado también indica que cada propietario tiene solamente una farmacia.

### 4.3. TUVO_PROPIETARIO

Entidades participantes:

- FARMACIA.
- PROPIETARIO.

Semántica:

- Registra conceptualmente la titularidad histórica de una farmacia.
- Permite representar propietarios que tuvo una farmacia a lo largo del tiempo.

Atributos de la relación:

- fecha_inicio_titularidad.
- fecha_fin_titularidad.
- motivo_cambio.

Cardinalidad conceptual:

- FARMACIA: mínimo 0, máximo N.
- PROPIETARIO: mínimo 0, máximo N.

Clasificación:

- Relación histórica conceptual.

Justificación:

- La titularidad puede cambiar en un sistema real.
- Guardar solo el propietario actual impediría saber quién fue propietario anteriormente.
- En el modelo lógico esta relación se materializará como tabla histórica.

### 4.4. VENDE

Entidades participantes:

- FARMACIA.
- MEDICAMENTO.

Semántica:

- Cada farmacia vende varios medicamentos.
- Un medicamento se vende en varias farmacias.
- El precio de venta depende de la farmacia y del medicamento.

Atributo de la relación:

- precio_actual.

Cardinalidad conceptual:

- FARMACIA: mínimo 1, máximo N.
- MEDICAMENTO: mínimo 1, máximo N.

Participación:

- FARMACIA tiene participación total.
- MEDICAMENTO tiene participación total.

Clasificación:

- Relación M:N con atributo propio.

Justificación:

- El precio no pertenece exclusivamente a FARMACIA ni exclusivamente a MEDICAMENTO.
- El precio depende del par FARMACIA-MEDICAMENTO.

### 4.5. HISTORIZA_PRECIO

Entidades participantes:

- FARMACIA.
- MEDICAMENTO.

Semántica:

- Registra conceptualmente los cambios de precio de un medicamento vendido por una farmacia.

Atributos de la relación:

- precio.
- fecha_inicio_vigencia.
- fecha_fin_vigencia.
- motivo_cambio_precio.

Cardinalidad conceptual:

- FARMACIA: mínimo 0, máximo N.
- MEDICAMENTO: mínimo 0, máximo N.

Clasificación:

- Relación histórica conceptual.

Justificación:

- El precio puede cambiar con el tiempo.
- Guardar solo el precio actual eliminaría la trazabilidad de precios anteriores.
- En el modelo lógico esta relación se materializará como tabla histórica dependiente de la venta del medicamento por farmacia.

### 4.6. SE_COMPONE_DE

Entidades participantes:

- MEDICAMENTO.
- DROGA.

Semántica:

- Un medicamento se compone de una o varias drogas.
- Una droga puede componer varios medicamentos.

Cardinalidad conceptual:

- MEDICAMENTO: mínimo 1, máximo N.
- DROGA: mínimo 0, máximo N.

Participación:

- MEDICAMENTO tiene participación total.
- DROGA tiene participación parcial.

Clasificación:

- Relación M:N.

Justificación:

- El enunciado indica que se conocen las drogas de las cuales se compone cada medicamento.
- DROGA se trata como catálogo, por lo que puede existir una droga registrada antes de estar asociada a medicamentos.

### 4.7. COMPLEMENTA

Entidad participante:

- MEDICAMENTO.

Tipo:

- Relación recursiva.

Roles:

- medicamento_complementador.
- medicamento_complementado.

Semántica:

- Un medicamento puede complementar a otros medicamentos.
- Cada medicamento puede ser complementado por un solo medicamento.

Cardinalidad conceptual:

- Rol complementador: mínimo 0, máximo N.
- Rol complementado: mínimo 0, máximo 1.

Participación:

- Parcial en ambos roles.

Restricciones semánticas:

- Un medicamento no debería complementarse a sí mismo.
- La relación no se interpreta como simétrica.
- Si A complementa a B, no se asume automáticamente que B complementa a A.

## 5. Catálogos identificados

### 5.1. CIUDAD

Tipo:

- Catálogo geográfico.

Motivo:

- Normaliza nombres de ciudades y provincias.
- Es reutilizado por FARMACIA.
- Posee identificador natural compuesto.

### 5.2. DROGA

Tipo:

- Catálogo farmacológico.

Motivo:

- Evita manejar drogas como texto libre o lista multivaluada.
- Permite reutilización en varios medicamentos.
- Facilita control de integridad en la composición de medicamentos.

### 5.3. MEDICAMENTO

Tipo:

- Catálogo maestro operativo.

Motivo:

- Es una referencia reutilizada por farmacias.
- Es la base de relaciones de venta, composición y complementariedad.
- Tiene identificador único propio.

## 6. Históricos identificados

### 6.1. Histórico de titularidad

Representación conceptual:

- Relación TUVO_PROPIETARIO entre FARMACIA y PROPIETARIO.

Atributos temporales:

- fecha_inicio_titularidad.
- fecha_fin_titularidad.
- motivo_cambio.

Propósito:

- Conservar la historia de propietarios de cada farmacia.

Transformación lógica esperada:

- Tabla histórica de titularidad.

### 6.2. Histórico de precios

Representación conceptual:

- Relación HISTORIZA_PRECIO entre FARMACIA y MEDICAMENTO.

Atributos temporales:

- precio.
- fecha_inicio_vigencia.
- fecha_fin_vigencia.
- motivo_cambio_precio.

Propósito:

- Conservar los precios anteriores y vigentes por farmacia y medicamento.

Transformación lógica esperada:

- Tabla histórica de precios.

## 7. Reglas de negocio

RN-01. Cada farmacia tiene un nombre único en todo el sistema.

RN-02. Cada farmacia tiene un domicilio.

RN-03. Cada farmacia se ubica en exactamente una ciudad.

RN-04. Una ciudad puede tener cero, una o varias farmacias registradas.

RN-05. Cada ciudad se identifica por nombre y provincia.

RN-06. De cada ciudad se conoce nombre, provincia, cantidad de habitantes y superficie.

RN-07. Una farmacia puede tener cero o un propietario actual.

RN-08. Cada propietario tiene exactamente una farmacia actual.

RN-09. Puede haber farmacias sin propietario.

RN-10. Cada propietario tiene DNI único.

RN-11. El domicilio del propietario está compuesto por calle, número, código postal y ciudad.

RN-12. Una farmacia vende uno o varios medicamentos.

RN-13. Un medicamento se vende en una o varias farmacias.

RN-14. El precio actual depende del par farmacia-medicamento.

RN-15. El precio puede variar históricamente por farmacia y medicamento.

RN-16. Un medicamento tiene id único.

RN-17. Un medicamento tiene nombre comercial.

RN-18. Un medicamento se compone de una o varias drogas.

RN-19. Una droga puede componer cero, uno o varios medicamentos.

RN-20. Un medicamento puede complementar a cero, uno o varios medicamentos.

RN-21. Un medicamento puede ser complementado por cero o un medicamento.

RN-22. Un medicamento no debe complementarse a sí mismo.

RN-23. La relación de complementariedad no es simétrica por defecto.

RN-24. El propietario actual debe poder consultarse sin perder la titularidad histórica.

RN-25. El precio actual debe poder consultarse sin perder el histórico de precios.

## 8. Supuestos controlados

S-01. CIUDAD se permite sin farmacias porque se maneja como catálogo.

S-02. DROGA se permite sin medicamentos porque se maneja como catálogo.

S-03. MEDICAMENTO se maneja como catálogo maestro operativo, aunque participa en ventas.

S-04. No se incorporan estados de farmacia en el modelo conceptual porque el enunciado no los define.

S-05. No se incorporan entidades débiles en el modelo conceptual porque las entidades principales tienen identificador propio.

S-06. Las relaciones históricas se representan conceptualmente mediante rombos con atributos temporales.

S-07. En el modelo lógico las relaciones históricas se materializarán como tablas históricas.

S-08. No se aplica generalización/especialización porque el dominio no presenta supertipos ni subtipos con atributos diferenciados.

## 9. Elementos que se resolverán en el modelo lógico

- Transformación de la relación M:N VENDE.
- Transformación de la relación M:N SE_COMPONE_DE.
- Transformación de la relación recursiva COMPLEMENTA.
- Transformación de TUVO_PROPIETARIO en tabla histórica.
- Transformación de HISTORIZA_PRECIO en tabla histórica.
- Definición de claves primarias.
- Definición de claves foráneas.
- Definición de tipos SQL.
- Definición de nulidad.
- Definición de restricciones CHECK, UNIQUE y reglas temporales.
- Identificación final de tablas catálogo, maestras, asociativas e históricas.
- Diagramas de estado para los históricos.
