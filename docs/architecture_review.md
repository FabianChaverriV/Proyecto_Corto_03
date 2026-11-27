# Informe de revisión de arquitectura

## Proyecto Corto 03 — Procesador RV32I con Pipeline

### 1. Objetivo

Documentar las decisiones de diseño, las revisiones realizadas durante el desarrollo y las modificaciones incorporadas en la arquitectura del procesador RV32I segmentado.

### 2. Proceso de desarrollo

El proyecto se desarrolló mediante una metodología incremental, siguiendo las siguientes etapas:

1. Definición de la intención de diseño.
2. Elaboración de la especificación de arquitectura.
3. Definición de las interfaces de los módulos.
4. Elaboración de diagramas de arquitectura.
5. Revisión y aprobación de las decisiones de diseño.
6. Implementación individual de los módulos.
7. Verificación mediante testbenches.
8. Integración de las etapas del procesador.
9. Verificación funcional del sistema completo.
10. Documentación de resultados y evidencias.

### 3. Decisiones de arquitectura

| Elemento | Decisión | Justificación |
|---|---|---|
| Arquitectura | RV32I de 32 bits | Implementación del conjunto de instrucciones definido para el proyecto. |
| Segmentación | Cinco etapas | Permite solapar la ejecución de instrucciones. |
| Memorias | Harvard | Evita conflictos estructurales entre la búsqueda de instrucciones y los accesos a datos. |
| Memoria de instrucciones | 4 KiB | Capacidad suficiente para los programas de verificación. |
| Memoria de datos | 4 KiB | Permite verificar diferentes tamaños y direcciones de acceso. |
| Banco de registros | 32 registros de 32 bits | Organización correspondiente a RV32I. |
| Reset | Asíncrono activo en bajo | Inicialización de los elementos secuenciales. |
| PC inicial | 0x00000000 | Punto de inicio definido para los programas. |
| Forwarding | EX/MEM y MEM/WB | Reduce las detenciones por dependencias de datos. |
| Hazard Detection | Stall de un ciclo para Load-Use | Permite esperar la disponibilidad del dato leído. |
| Branch Prediction | BHT de 64 entradas | Permite almacenar el historial de los branches. |
| Contadores | Saturantes de dos bits | Evita modificar la predicción ante un único resultado contrario cuando el contador se encuentra en un estado fuerte. |
| Resolución de saltos | Etapa EX | Permite comparar operandos y calcular el destino real. |
| Organización de datos | Little Endian | Define la distribución de los bytes en memoria. |

### 4. Organización jerárquica

El procesador se encuentra dividido en 25 módulos SystemVerilog, organizados en cuatro niveles de abstracción:

- Nivel 1: módulo principal del procesador.
- Nivel 2: cinco etapas del pipeline.
- Nivel 3: unidades funcionales, registros de segmentación y unidades de control.
- Nivel 4: componentes básicos reutilizables.

Esta organización permite desarrollar y verificar los componentes de manera independiente antes de integrarlos al sistema completo.

### 5. Revisión de mecanismos de control

#### 5.1. Forwarding

Se estableció que los resultados provenientes de EX/MEM deben tener prioridad sobre los resultados de MEM/WB cuando ambos corresponden al mismo registro fuente.

También se estableció que el registro x0 no debe generar dependencias de forwarding y que los resultados de instrucciones Load no pueden adelantarse desde EX/MEM antes de completar el acceso a memoria.

#### 5.2. Hazard Detection

Se definió que una dependencia Load-Use requiere detener temporalmente el contador de programa y el registro IF/ID, además de insertar una burbuja en ID/EX.

La corrección de una predicción incorrecta tiene prioridad sobre una solicitud de stall.

#### 5.3. Branch Prediction

Se seleccionó un predictor dinámico basado en una tabla BHT de 64 entradas con contadores saturantes de dos bits.

Los contadores se inicializan en el estado 01, correspondiente a una predicción débilmente no tomada.

La tabla se actualiza únicamente cuando se resuelve un branch condicional válido.

Las instrucciones JAL se predicen directamente mediante su dirección destino, mientras que JALR utiliza inicialmente PC + 4 como dirección especulativa.

### 6. Ajustes identificados durante el desarrollo

| ID | Aspecto revisado | Solución incorporada |
|---|---|---|
| REV-01 | Validez de instrucciones obtenidas de memoria | Incorporación de una señal de validez para detectar direcciones inválidas. |
| REV-02 | Dependencias simultáneas de registros | Prioridad del resultado más reciente durante el forwarding. |
| REV-03 | Dependencias Load-Use | Retención de PC e IF/ID e inserción de una burbuja. |
| REV-04 | Predicciones incorrectas | Limpieza de las instrucciones más jóvenes y redirección del PC. |
| REV-05 | Dirección destino de JALR | Eliminación del bit menos significativo. |
| REV-06 | Accesos desalineados y fuera de rango | Validación de las direcciones de memoria. |
| REV-07 | Protección del registro x0 | Bloqueo de escrituras y exclusión del forwarding. |
| REV-08 | Instrucciones ilegales | Desactivación de las señales de control y descarte de la instrucción. |
| REV-09 | Escrituras de trayectoria incorrecta | Eliminación de instrucciones especulativas mediante flush. |

### 7. Uso de inteligencia artificial

Se utilizó inteligencia artificial como herramienta de apoyo durante la definición de la arquitectura, la elaboración de diagramas, la generación de código SystemVerilog, el desarrollo de testbenches y la preparación de documentación.

Las propuestas de arquitectura fueron presentadas para revisión antes de iniciar la implementación de los módulos.

Los integrantes responsables del proyecto realizaron las simulaciones en el entorno local, comprobaron los resultados reportados por los testbenches e inspeccionaron las formas de onda mediante GTKWave.

La inteligencia artificial se utilizó como apoyo al proceso de ingeniería, sin sustituir la responsabilidad de los integrantes sobre la revisión, comprensión y validación del diseño final.

### 8. Resultados de la revisión

De acuerdo con los resultados reportados durante el desarrollo:

- Los 25 módulos fueron implementados y evaluados.
- Las cinco etapas del pipeline fueron integradas.
- Las 37 instrucciones contempladas en la arquitectura fueron evaluadas.
- Los siete programas de integración superaron sus comprobaciones.
- Se reportaron 249 comprobaciones de integración aprobadas.
- Se recopilaron ocho capturas de formas de onda como evidencias de simulación.

### 9. Limitaciones del diseño

El procesador no contempla interrupciones, excepciones, memoria caché, periféricos externos ni ejecución fuera de orden.

Los accesos inválidos a memoria y las instrucciones ilegales se descartan según las decisiones adoptadas para el proyecto.

La verificación se limita al comportamiento funcional mediante simulación RTL. No se ha realizado una validación física sobre FPGA ni un análisis de temporización posterior a la síntesis.

### 10. Conclusión

La revisión incremental de la arquitectura permitió establecer una estructura modular y verificar los mecanismos necesarios para el funcionamiento del procesador segmentado.

Los resultados reportados de las pruebas individuales y de integración respaldan el cumplimiento de los requisitos funcionales evaluados, dentro del alcance y las limitaciones definidos para el proyecto.