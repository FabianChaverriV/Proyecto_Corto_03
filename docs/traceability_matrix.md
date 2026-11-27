# Matriz de trazabilidad

## Proyecto corto 03 — Procesador RV32I con Pipeline

### 1. Objetivo

Establecer la relación entre los requisitos funcionales del procesador, las decisiones de arquitectura, los módulos implementados en SystemVerilog y las pruebas realizadas para verificar su funcionamiento.

### 2. Requisitos funcionales

| ID | Requisito | Solución arquitectónica | Módulos RTL | Verificación | Estado |
|---|---|---|---|---|---|
| RF-01 | Procesamiento de instrucciones de 32 bits | Datapath RV32I | alu, control_unit, immediate_generator | tb_instruction_set | Aprobado |
| RF-02 | Pipeline de cinco etapas | IF, ID, EX, MEM y WB | rv32i_pipeline y módulos de etapas | tb_rv32i_pipeline | Aprobado |
| RF-03 | Almacenamiento entre etapas | Cuatro registros de segmentación | if_id_reg, id_ex_reg, ex_mem_reg, mem_wb_reg | Testbenches de registros | Aprobado |
| RF-04 | Banco de 32 registros | Dos puertos de lectura y uno de escritura | register_file | tb_register_file, tb_instruction_set | Aprobado |
| RF-05 | Protección del registro x0 | Escritura deshabilitada para x0 | register_file, wb_stage, forwarding_unit | tb_forwarding, tb_hazard | Aprobado |
| RF-06 | Operaciones aritméticas y lógicas | ALU de 32 bits | alu, ex_stage | tb_alu, tb_instruction_set | Aprobado |
| RF-07 | Generación de inmediatos | Decodificación de formatos I, S, B, U y J | immediate_generator | tb_immediate_generator, tb_instruction_set | Aprobado |
| RF-08 | Accesos a memoria | Memorias independientes de instrucciones y datos | instruction_memory, data_memory, mem_stage | tb_memory | Aprobado |
| RF-09 | Detección de riesgos | Stall e inserción de burbujas ante Load-Use | hazard_detection_unit | tb_hazard | Aprobado |
| RF-10 | Adelantamiento de resultados | Forwarding desde EX/MEM y MEM/WB | forwarding_unit, ex_stage, mem_stage | tb_forwarding | Aprobado |
| RF-11 | Predicción de saltos | BHT de 64 entradas con contadores de dos bits | branch_predictor, if_stage | tb_branch_prediction | Aprobado |
| RF-12 | Corrección de predicciones | Redirección del PC y flush del pipeline | ex_stage, hazard_detection_unit, if_stage | tb_branch_prediction, tb_jump | Aprobado |

### 3. Requisitos adicionales de diseño

| ID | Requisito | Implementación | Verificación | Estado |
|---|---|---|---|---|
| RA-01 | Reset asíncrono activo en bajo | Registros y unidades secuenciales | Pruebas unitarias de reset | Aprobado |
| RA-02 | PC inicial igual a cero | Registro del PC | tb_if_stage, tb_rv32i_pipeline | Aprobado |
| RA-03 | Memorias de 4 KiB independientes | instruction_memory, data_memory | Pruebas unitarias de memoria | Aprobado |
| RA-04 | Organización Little Endian | data_memory | tb_memory | Aprobado |
| RA-05 | Rechazo de accesos inválidos | Validación de dirección y alineamiento | tb_memory | Aprobado |
| RA-06 | Prioridad del forwarding más reciente | EX/MEM sobre MEM/WB | tb_forwarding | Aprobado |
| RA-07 | Saltos JAL y JALR | Cálculo de destino y dirección de retorno | tb_jump | Aprobado |
| RA-08 | Descarte de instrucciones ilegales | Validación durante la decodificación | tb_control_unit, tb_instruction_set | Aprobado |

### 4. Resultados de integración

| Prueba | Comprobaciones | Resultado |
|---|---:|---|
| Integración general | 20 | Aprobado |
| Predicción de saltos | 15 | Aprobado |
| Forwarding | 22 | Aprobado |
| Detección de riesgos | 22 | Aprobado |
| JAL y JALR | 81 | Aprobado |
| Accesos a memoria | 35 | Aprobado |
| Conjunto de instrucciones | 54 | Aprobado |
| **Total** | **249** | **Aprobado** |

### 5. Alcance de la verificación

Las pruebas unitarias y de integración permiten comprobar el comportamiento funcional de los 25 módulos desarrollados y de las 37 instrucciones RV32I contempladas en la especificación del proyecto.

La verificación corresponde a simulaciones funcionales realizadas mediante Icarus Verilog y al análisis de formas de onda mediante GTKWave. No constituye una certificación exhaustiva del estándar RV32I ni una validación física sobre FPGA.

### 6. Conclusión

Los resultados reportados de las simulaciones permiten establecer que el procesador satisface los requisitos funcionales evaluados, incluyendo la ejecución segmentada, la detección de riesgos, el adelantamiento de datos y la predicción de saltos. La organización modular facilita la identificación de los componentes responsables de cada requisito y su correspondiente verificación.