# Especificación de interfaces — RV32I Pipeline

Versión 1.0 — propuesta para revisión humana previa al RTL.

## Convenciones

Todas las señales son unsigned salvo operaciones que requieren interpretación con signo. `i_` indica entrada, `o_` salida; `_n` indica activo bajo. Los registros usan flanco positivo y reset asíncrono activo bajo. Las memorias conservan su contenido durante reset. Los anchos se expresan en bits. Las señales agrupadas a continuación son contratos lógicos; se expandirán a puertos individuales o tipos compartidos al implementar.

## 1. Módulos comunes

| Módulo | Parámetros | Entradas | Salidas |
|---|---|---|---|
| register | WIDTH=32 | i_clk:1, i_rst_n:1, i_en:1, i_clear:1, i_d:WIDTH | o_q:WIDTH |
| mux2 | WIDTH=32 | i_d0, i_d1:WIDTH; i_sel:1 | o_y:WIDTH |
| mux3 | WIDTH=32 | i_d0, i_d1, i_d2:WIDTH; i_sel:2 | o_y:WIDTH |
| mux4 | WIDTH=32 | i_d0, i_d1, i_d2, i_d3:WIDTH; i_sel:2 | o_y:WIDTH |
| adder | WIDTH=32 | i_a, i_b:WIDTH | o_sum:WIDTH |

Prioridad del registro: reset > clear > enable > retención. mux3 selecciona cero para código reservado 11.

## 2. Datapath

| Módulo | Entradas | Salidas |
|---|---|---|
| alu | i_a, i_b:32; i_alu_op:4 | o_result:32 |
| register_file | i_clk, i_rst_n, i_we:1; i_rs1, i_rs2, i_rd:5; i_wdata:32 | o_rdata1, o_rdata2:32 |
| immediate_generator | i_instr:32 | o_imm:32 |
| instruction_memory | i_addr:32 | o_instr:32; o_valid:1 |
| data_memory | i_clk, i_rst_n, i_valid, i_read, i_write, i_unsigned:1; i_size:2; i_addr, i_wdata:32 | o_rdata:32; o_access_ok:1 |
| branch_comparator | i_a, i_b:32; i_funct3:3 | o_taken:1 |

Memorias independientes de 4096 bytes cada una. Lecturas combinacionales, escritura de datos síncrona. La memoria de datos incorpora validación de rango, alineación, habilitación de bytes y extensión. Accesos inválidos no escriben memoria ni registros. Para accesos de datos válidos se exige exactamente una operación de lectura o escritura; sin operación, access_ok=1. El banco de registros conserva x0=0 y aplica bypass WB→ID.

## 3. Codificaciones y control

ALU op (4 bits): 0 ADD, 1 SUB, 2 SLL, 3 SLT, 4 SLTU, 5 XOR, 6 SRL, 7 SRA, 8 OR, 9 AND, 10 PASS_B (LUI). Otros códigos producen cero.

ResultSrc (2 bits): 00 ALU, 01 memoria, 10 PC+4, 11 PC+imm.
ForwardA/B (2 bits): 00 original, 01 MEM/WB, 10 EX/MEM, 11 reservado.
MemSize (2 bits): 00 byte, 01 halfword, 10 word, 11 inválido.
Jump (2 bits): 00 ninguno, 01 JAL, 10 JALR, 11 reservado.

### control_unit

Entrada: i_instr[31:0]. Salidas: o_legal, o_uses_rs1, o_uses_rs2, o_reg_write, o_mem_read, o_mem_write, o_mem_unsigned, o_alu_src_imm, o_branch (1 bit cada una); o_alu_op[3:0], o_result_src[1:0], o_mem_size[1:0], o_jump[1:0]. Instrucciones no soportadas o codificaciones ilegales no tienen efectos laterales.

### forwarding_unit

Entradas: i_rs1, i_rs2, i_ex_rd, i_wb_rd (5); i_valid, i_uses_rs1, i_uses_rs2, i_ex_valid, i_ex_reg_write, i_ex_mem_read, i_wb_valid, i_wb_reg_write (1). Salidas: o_forward_a, o_forward_b (2). Prioridad EX/MEM sobre MEM/WB. Un load pendiente de EX/MEM bloquea el adelantamiento de un valor anterior del mismo registro.

### hazard_detection_unit

Entradas: i_id_valid, i_id_uses_rs1, i_id_uses_rs2, i_ex_valid, i_ex_mem_read, i_mispredict (1); i_id_rs1, i_id_rs2, i_ex_rd (5). Salidas: o_stall_pc, o_stall_if_id, o_flush_if_id, o_flush_id_ex, o_redirect_pc (1). Prioridad corrección de PC sobre load-use. No se detienen EX/MEM ni MEM/WB.

### branch_predictor

Entradas: i_clk, i_rst_n, i_update_valid, i_actual_taken (1); i_fetch_pc, i_update_pc (32). Salida: o_predict_taken (1). BHT de 64 contadores de 2 bits, índice PC[7:2], reset 01, actualización únicamente de branches condicionales válidos resueltos en EX. Lectura combinacional; escritura al flanco positivo.

## 4. Registros de segmentación

Cada registro tiene i_clk, i_rst_n, i_en, i_flush (1), entradas i_ y salidas o_ para todos los campos de su paquete. Flush invalida el paquete; prioridad reset > flush > enable. EX/MEM y MEM/WB mantienen enable=1 y flush=0 durante stalls y correcciones normales.

| Paquete | Campos de 32 bits | Campos de 5 bits | Otros campos |
|---|---|---|---|
| IF/ID | instr, pc, pc_plus4, predicted_pc | — | valid, predicted_taken (1) |
| ID/EX | pc, pc_plus4, predicted_pc, rs1_data, rs2_data, imm | rs1, rs2, rd | valid, predicted_taken, uses_rs1, uses_rs2, reg_write, mem_read, mem_write, mem_unsigned, alu_src_imm, branch (1); alu_op (4); funct3 (3); result_src, mem_size, jump (2) |
| EX/MEM | alu_result, auipc_result, store_data, pc_plus4 | rd | valid, reg_write, mem_read, mem_write, mem_unsigned (1); result_src, mem_size (2) |
| MEM/WB | alu_result, auipc_result, load_data, pc_plus4 | rd | valid, reg_write (1); result_src (2) |

## 5. Interfaces de etapas

Los paquetes son los definidos en la sección anterior. Cada etapa contiene los bloques de su diagrama y su registro de salida cuando corresponde; WB no tiene registro de salida. El top conecta las etapas y las unidades de riesgos. Los nombres de paquetes son abreviaturas documentales, no sintaxis SystemVerilog.

| Etapa | Entradas | Salidas |
|---|---|---|
| if_stage | i_clk, i_rst_n, i_stall_pc, i_stall_if_id, i_flush_if_id, i_redirect_pc, i_predict_taken (1); i_correct_pc (32) | o_fetch_pc (32); paquete IF/ID |
| id_stage | i_clk, i_rst_n, i_flush_id_ex, i_wb_we (1); i_wb_rd (5); i_wb_data (32); paquete IF/ID | paquete ID/EX; o_id_valid, o_id_uses_rs1, o_id_uses_rs2 (1); o_id_rs1, o_id_rs2 (5) |
| ex_stage | i_clk, i_rst_n (1); paquete ID/EX; i_forward_a, i_forward_b (2); i_ex_forward_data, i_wb_data (32) | paquete EX/MEM; o_mispredict, o_update_valid, o_actual_taken (1); o_correct_pc, o_update_pc (32) |
| mem_stage | i_clk, i_rst_n (1); paquete EX/MEM | paquete MEM/WB; o_ex_forward_data (32) |
| wb_stage | i_rst_n (1); paquete MEM/WB | o_wb_we (1); o_wb_rd (5); o_wb_data (32) |

IF calcula PC+4 y destinos B/J directos; JALR se predice secuencial. EX calcula PC real siguiente y compara con predicted_pc; JALR limpia bit 0. MEM selecciona el valor adelantable de EX/MEM (ALU, PC+4 o AUIPC), nunca la dirección de un load. WB selecciona resultado final y habilita escritura solo si valid, reg_write, rd!=0 y reset inactivo.

## 6. Módulo superior

`rv32i_pipeline`: entradas i_clk, i_rst_n (1 bit cada una); sin salidas externas. Las señales internas serán observables jerárquicamente desde testbenches. El PC se reinicia a cero. Las instrucciones fuera de memoria se invalidan. No se implementan excepciones ni periféricos.

## 7. Revisión antes de RTL

- [ ] Comparar interfaces con los nueve diagramas y la especificación formal.
- [ ] Confirmar codificaciones de control y ubicación de registros.
- [ ] Confirmar lista de instrucciones y comportamiento de accesos inválidos.
- [ ] Confirmar conexiones de forwarding, stall, flush y actualización BHT.
- [ ] Revisar con el capítulo 4 y las instrucciones docentes.
- [ ] Aprobar arquitectura antes de implementar.

Esta versión no ha sido contrastada con los archivos locales del repositorio ni compilada. Las interfaces pueden ajustarse durante la revisión, manteniendo trazabilidad de los cambios.
