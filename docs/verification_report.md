# Informe de verificación funcional

## Proyecto Corto 03 — Procesador RV32I con Pipeline

### 1. Introducción

El presente documento describe el proceso de verificación funcional del procesador RV32I segmentado en cinco etapas, desarrollado mediante SystemVerilog.

La verificación se realizó de manera incremental, comenzando con los componentes individuales, continuando con la integración de las etapas y finalizando con la ejecución de programas sobre el procesador completo.

### 2. Objetivos de verificación

- Comprobar el funcionamiento individual de los módulos.
- Verificar la comunicación entre las cinco etapas del pipeline.
- Validar la ejecución de las 37 instrucciones implementadas.
- Comprobar la detección y resolución de riesgos de datos.
- Verificar el funcionamiento del forwarding.
- Validar el predictor de saltos y la recuperación ante predicciones incorrectas.
- Comprobar los accesos a memoria y la protección contra operaciones inválidas.

### 3. Herramientas utilizadas

| Herramienta | Función |
|---|---|
| SystemVerilog | Descripción del hardware y desarrollo de testbenches |
| Icarus Verilog 12.0 | Compilación y simulación funcional |
| VVP | Ejecución de las simulaciones |
| GTKWave | Visualización de formas de onda |
| Visual Studio Code | Desarrollo y edición del código |
| Git | Control de versiones |
| GitHub | Almacenamiento del repositorio |
| Draw.io | Elaboración de diagramas de arquitectura |

### 4. Metodología de verificación

Se utilizó una metodología de verificación incremental y modular. Cada componente fue desarrollado de acuerdo con la especificación de arquitectura y posteriormente evaluado mediante un testbench.

Los testbenches utilizan comprobaciones automáticas que comparan los resultados obtenidos con los valores esperados. Cuando se detecta una discrepancia, la simulación se detiene mediante la función $fatal.

Adicionalmente, se generan archivos VCD que permiten inspeccionar el comportamiento temporal de las señales internas del procesador.

### 5. Verificación individual de módulos

#### 5.1. Componentes comunes

| Módulo | Aspectos evaluados | Resultado |
|---|---|---|
| register | Reset, habilitación, limpieza y retención | Aprobado |
| mux2 | Selección de dos entradas | Aprobado |
| mux3 | Selección de tres entradas | Aprobado |
| mux4 | Selección de cuatro entradas | Aprobado |
| adder | Suma binaria y desbordamiento | Aprobado |

#### 5.2. Datapath

| Módulo | Aspectos evaluados | Resultado |
|---|---|---|
| alu | Operaciones aritméticas y lógicas | Aprobado |
| register_file | Lectura, escritura, reset y protección de x0 | Aprobado |
| immediate_generator | Generación y extensión de inmediatos | Aprobado |
| instruction_memory | Lectura, alineamiento y límites | Aprobado |
| data_memory | Lectura, escritura y extensión de signo | Aprobado |
| branch_comparator | Comparaciones con y sin signo | Aprobado |

#### 5.3. Unidades de control

| Módulo | Aspectos evaluados | Resultado |
|---|---|---|
| control_unit | Decodificación de instrucciones | Aprobado |
| forwarding_unit | Selección y prioridad de operandos | Aprobado |
| hazard_detection_unit | Stalls, flushes y redirección | Aprobado |
| branch_predictor | Contadores saturantes de dos bits | Aprobado |

#### 5.4. Registros de segmentación

| Módulo | Aspectos evaluados | Resultado |
|---|---|---|
| if_id_reg | Transferencia, retención y limpieza | Aprobado |
| id_ex_reg | Transferencia de datos y señales de control | Aprobado |
| ex_mem_reg | Transferencia de resultados de ejecución | Aprobado |
| mem_wb_reg | Transferencia de resultados hacia WB | Aprobado |

#### 5.5. Etapas del procesador

| Módulo | Aspectos evaluados | Resultado |
|---|---|---|
| if_stage | Búsqueda de instrucciones y actualización del PC | Aprobado |
| id_stage | Decodificación y lectura de registros | Aprobado |
| ex_stage | Ejecución, forwarding y resolución de saltos | Aprobado |
| mem_stage | Accesos a memoria y validación de resultados | Aprobado |
| wb_stage | Selección y escritura del resultado final | Aprobado |
| rv32i_pipeline | Integración completa del procesador | Aprobado |

### 6. Verificación mediante programas de integración

#### 6.1. Integración general

Archivo: integration_test.hex

Testbench: tb_rv32i_pipeline.sv

Se verificó la ejecución de instrucciones aritméticas, accesos a memoria, dependencias de datos y saltos dentro del procesador completo.

Resultado reportado: 20 comprobaciones aprobadas.

#### 6.2. Predicción de saltos

Archivo: branch_prediction_test.hex

Testbench: tb_branch_prediction.sv

Se evaluó el comportamiento dinámico de la tabla de historial de saltos (BHT) mediante un programa que contiene un ciclo repetitivo y diferentes resultados de comparación.

| Parámetro | Resultado esperado |
|---|---:|
| Branches ejecutados | 6 |
| Branches tomados | 5 |
| Branches no tomados | 1 |
| Predicciones incorrectas | 3 |
| Precisión de predicción | 50 % |
| Comprobaciones aprobadas | 15 |

La precisión obtenida corresponde exclusivamente al programa de prueba utilizado y no representa el rendimiento general del predictor.

#### 6.3. Forwarding

Archivo: forwarding_test.hex

Testbench: tb_forwarding.sv

Se verificó la transferencia de resultados desde las etapas EX/MEM y MEM/WB hacia la etapa EX, incluyendo la prioridad del resultado más reciente y el adelantamiento de datos para instrucciones Store.

| Parámetro | Resultado esperado |
|---|---:|
| Stalls | 0 |
| Predicciones incorrectas | 0 |
| Prioridad EX/MEM verificada | Sí |
| Forwarding hacia Store | Sí |
| Forwarding de AUIPC | Sí |
| Comprobaciones aprobadas | 22 |

#### 6.4. Detección de riesgos

Archivo: hazard_test.hex

Testbench: tb_hazard.sv

Se verificó la detección de dependencias Load-Use, la retención del PC, la conservación del registro IF/ID y la inserción de burbujas en ID/EX.

| Parámetro | Resultado esperado |
|---|---:|
| Stalls totales | 3 |
| Dependencias Load-ALU | 1 |
| Dependencias Load-Store | 1 |
| Dependencias Load-Branch | 1 |
| Stalls innecesarios | 0 |
| Predicciones incorrectas | 1 |
| Comprobaciones aprobadas | 22 |

#### 6.5. Saltos JAL y JALR

Archivo: jump_test.hex

Testbench: tb_jump.sv

Se verificó el cálculo de las direcciones de salto y retorno, el forwarding hacia JALR y la eliminación del bit menos significativo de su dirección destino.

| Parámetro | Resultado esperado |
|---|---:|
| Instrucciones JALR ejecutadas | 2 |
| Redirecciones del pipeline | 2 |
| Stalls | 0 |
| Actualizaciones de BHT | 0 |
| Comprobaciones aprobadas | 81 |

#### 6.6. Accesos a memoria

Archivo: memory_test.hex

Testbench: tb_memory.sv

Se verificaron las operaciones LB, LBU, LH, LHU, LW, SB, SH y SW. También se evaluaron la organización Little Endian, la extensión de signo, los límites de memoria y el rechazo de accesos desalineados.

| Parámetro | Resultado esperado |
|---|---:|
| Solicitudes de lectura | 13 |
| Solicitudes de escritura | 6 |
| Stalls | 0 |
| Predicciones incorrectas | 1 |
| Comprobaciones aprobadas | 35 |

Los contadores incluyen las solicitudes que llegan a MEM, aunque posteriormente sean rechazadas por ser inválidas.

#### 6.7. Conjunto de instrucciones

Archivo: instruction_set_test.hex

Testbench: tb_instruction_set.sv

Se verificó la ejecución de las 37 instrucciones contempladas en la arquitectura, incluyendo operaciones aritméticas, lógicas, accesos a memoria y transferencias de control.

| Parámetro | Resultado esperado |
|---|---:|
| Instrucciones diferentes evaluadas | 37 |
| Branches ejecutados | 6 |
| Loads | 5 |
| Stores | 3 |
| Stalls | 0 |
| Predicciones incorrectas | 7 |
| Escrituras en registros | 31 |
| Instrucciones ilegales descartadas | 1 |
| Comprobaciones aprobadas | 54 |

### 7. Resumen de resultados

| Programa de integración | Comprobaciones | Estado reportado |
|---|---:|---|
| Integración general | 20 | Aprobado |
| Predicción de saltos | 15 | Aprobado |
| Forwarding | 22 | Aprobado |
| Detección de riesgos | 22 | Aprobado |
| JAL y JALR | 81 | Aprobado |
| Accesos a memoria | 35 | Aprobado |
| Conjunto de instrucciones | 54 | Aprobado |
| **Total** | **249** | **Aprobado** |

Las comprobaciones anteriores corresponden a las pruebas de integración y son adicionales a las pruebas individuales de los módulos.

### 8. Evidencias de simulación

Las evidencias de simulación se almacenarán en el directorio results/evidence.

#### 8.1. Integración general

![Integración general](../results/evidence/01_integration.png)

#### 8.2. Predicción de saltos

![Predicción de saltos](../results/evidence/02_branch_prediction.png)

#### 8.3. Forwarding

![Forwarding](../results/evidence/03_forwarding.png)

#### 8.4. Detección de riesgos

![Detección de riesgos](../results/evidence/04_hazard.png)

#### 8.5. Saltos JAL y JALR

![Saltos](../results/evidence/05_jump.png)

#### 8.6. Accesos a memoria

![Memoria](../results/evidence/06_memory.png)

#### 8.7. Conjunto de instrucciones

![Conjunto de instrucciones](../results/evidence/07_instruction_set.png)

### 9. Limitaciones

La verificación realizada corresponde a simulaciones funcionales del diseño RTL. No se realizaron pruebas físicas sobre FPGA ni análisis de temporización posteriores a la síntesis.

El procesador no contempla interrupciones, excepciones, memoria caché ni periféricos externos. Los accesos inválidos son descartados de acuerdo con la especificación de arquitectura.

Las pruebas realizadas no constituyen una certificación exhaustiva de conformidad con el estándar RV32I.

### 10. Conclusiones

Los resultados reportados permiten comprobar el funcionamiento de la arquitectura segmentada de cinco etapas y de sus principales mecanismos de control.

La detección de riesgos permite introducir burbujas cuando existen dependencias Load-Use, mientras que el forwarding reduce la necesidad de detener el pipeline ante otras dependencias de datos.

El predictor de saltos mediante contadores saturantes de dos bits permite adaptar las predicciones al comportamiento de los branches. Cuando una predicción es incorrecta, el procesador redirige el contador de programa y descarta las instrucciones de la trayectoria incorrecta.

La metodología de desarrollo incremental facilitó la identificación de errores, la integración de componentes y la trazabilidad entre los requisitos, la implementación y las pruebas funcionales.