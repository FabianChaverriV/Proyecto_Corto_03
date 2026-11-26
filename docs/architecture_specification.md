
# Especificación de arquitectura
# Procesador RISC-V RV32I Pipeline

**Proyecto:** Proyecto Corto 03  
**Versión:** 1.0  
**Estado:** Pendiente de revisión de diseño  
**Lenguaje de implementación:** SystemVerilog  

---

## 1. Introducción

### 1.1 Propósito

Este documento establece las especificaciones
funcionales, estructurales y de operación para el
diseño de un procesador RISC-V de 32 bits con una
microarquitectura segmentada de cinco etapas.

La especificación servirá como referencia para
la implementación RTL, la integración de módulos
y la verificación mediante simulaciones.

### 1.2 Objetivo general

Diseñar, implementar y verificar un procesador
RV32I con arquitectura pipeline utilizando
SystemVerilog y herramientas de simulación digital.

### 1.3 Objetivos específicos

- Implementar las cinco etapas del pipeline.
- Diseñar componentes modulares y reutilizables.
- Implementar una unidad de detección de riesgos.
- Implementar una unidad de adelantamiento de datos.
- Implementar un predictor dinámico de saltos.
- Verificar el funcionamiento mediante testbenches.
- Analizar los resultados mediante formas de onda.

### 1.4 Alcance

El proyecto comprende el diseño RTL y la simulación
funcional del procesador.

Quedan fuera del alcance:

- Implementación física en FPGA.
- Periféricos externos.
- Interrupciones y excepciones arquitectónicas.
- Sistemas operativos.
- Memorias caché.
- Extensiones de multiplicación y división.
- Instrucciones de sincronización y llamadas al sistema.

### 1.5 Acrónimos

| Acrónimo | Significado |
|---|---|
| RTL | Register Transfer Level |
| ISA | Instruction Set Architecture |
| PC | Program Counter |
| ALU | Arithmetic Logic Unit |
| IF | Instruction Fetch |
| ID | Instruction Decode |
| EX | Execution |
| MEM | Memory Access |
| WB | Write Back |
| BHT | Branch History Table |
| RAW | Read After Write |
| CPI | Cycles Per Instruction |
| NOP | No Operation |

### 1.6 Convenciones

Las señales de entrada utilizarán el prefijo `i_`.

Las señales de salida utilizarán el prefijo `o_`.

Las señales activas en bajo utilizarán el sufijo `_n`.

Las señales internas utilizarán nombres en minúscula
separados mediante guiones bajos.

Los módulos deberán utilizar nombres descriptivos.

---

## 2. Descripción general del sistema

El procesador implementará una arquitectura RISC-V
de 32 bits con cinco etapas de segmentación.

Cada instrucción recorrerá las etapas IF, ID, EX,
MEM y WB.

Las etapas estarán separadas mediante registros
de segmentación que almacenarán los datos y las
señales de control correspondientes.

Varias instrucciones podrán ejecutarse
simultáneamente en diferentes etapas.

En condiciones ideales, una vez lleno el pipeline,
podrá completarse una instrucción por ciclo de reloj.

### 2.1 Características principales

| Característica | Valor |
|---|---|
| Arquitectura | RV32I |
| Ancho de datos | 32 bits |
| Ancho de direcciones | 32 bits |
| Etapas | 5 |
| Registros generales | 32 |
| Tamaño de registro | 32 bits |
| Memoria de instrucciones | 4096 bytes |
| Memoria de datos | 4096 bytes |
| Organización de memoria | Little-endian |
| Dominios de reloj | 1 |
| Predictor | Dinámico de 2 bits |
| Resolución de saltos | EX |
| Reset | Asíncrono activo en bajo |
| Dirección inicial | 0x00000000 |

### 2.2 Diagrama conceptual

IF -> IF/ID -> ID -> ID/EX -> EX
   -> EX/MEM -> MEM -> MEM/WB -> WB

El sistema incluirá rutas de retroalimentación
para escritura de registros, adelantamiento
de datos y corrección del Program Counter.

---

## 3. Requerimientos de arquitectura

### 3.1 Requerimientos funcionales

- RF-01: El procesador deberá ejecutar las 37
  instrucciones RV32I definidas en este documento.

- RF-02: El procesador deberá implementar cinco
  etapas de segmentación.

- RF-03: El registro x0 deberá permanecer en cero.

- RF-04: El procesador deberá soportar operaciones
  aritméticas y lógicas de 32 bits.

- RF-05: El procesador deberá soportar operaciones
  de lectura y escritura de memoria.

- RF-06: El procesador deberá ejecutar saltos
  condicionales e incondicionales.

- RF-07: El procesador deberá detectar dependencias
  de datos entre instrucciones.

- RF-08: El procesador deberá implementar
  adelantamiento de datos.

- RF-09: El procesador deberá implementar
  predicción dinámica de saltos.

- RF-10: El procesador deberá descartar las
  instrucciones de rutas incorrectamente predichas.

- RF-11: El procesador deberá detener temporalmente
  el pipeline cuando una dependencia no pueda
  resolverse mediante forwarding.

- RF-12: Las instrucciones invalidadas no deberán
  modificar registros ni memoria.

### 3.2 Requerimientos estructurales

- RE-01: El diseño deberá utilizar SystemVerilog.

- RE-02: Los módulos RTL deberán ser sintetizables.

- RE-03: El diseño deberá ser modular.

- RE-04: Los componentes comunes deberán ser
  reutilizables y parametrizables.

- RE-05: Las memorias de instrucciones y datos
  deberán ser independientes.

- RE-06: El diseño deberá utilizar un único
  dominio de reloj.

- RE-07: Los registros de segmentación deberán
  transportar datos, señales de control y una
  señal de validez.

- RE-08: El código de simulación no sintetizable
  deberá mantenerse separado del código RTL.

---

## 4. Jerarquía del diseño

El procesador estará organizado en cuatro niveles.

### 4.1 Nivel 1: Procesador completo

Módulo principal encargado de integrar todas las
etapas, registros de segmentación y unidades
de gestión de riesgos.

Módulo propuesto:

- rv32i_top

### 4.2 Nivel 2: Etapas del procesador

- if_stage
- id_stage
- ex_stage
- mem_stage
- wb_stage

### 4.3 Nivel 3: Componentes internos

Instruction Fetch:

- Program Counter.
- Memoria de instrucciones.
- Sumador PC + 4.
- Multiplexor del siguiente PC.
- Predictor de saltos.

Instruction Decode:

- Banco de registros.
- Generador de inmediatos.
- Unidad de control.
- Decodificador de instrucciones.

Execution:

- ALU.
- Multiplexores de operandos.
- Sumador de direcciones.
- Unidad de adelantamiento.
- Evaluación de saltos.

Memory Access:

- Memoria de datos.
- Lógica de escritura por bytes.
- Lógica de extensión de datos.

Write Back:

- Multiplexor de selección del resultado.

Unidades adicionales:

- Registros de segmentación.
- Unidad de detección de riesgos.
- Lógica de corrección de predicciones.

### 4.4 Nivel 4: Implementación RTL

Cada componente será implementado individualmente
mediante módulos SystemVerilog.

Los registros, sumadores y multiplexores deberán
ser parametrizables cuando corresponda.

---

## 5. Arquitectura del Datapath

### 5.1 Instruction Fetch (IF)

Esta etapa será responsable de obtener las
instrucciones desde la memoria de instrucciones.

Funciones:

- Almacenar la dirección actual en el PC.
- Leer la instrucción correspondiente.
- Calcular PC + 4.
- Consultar el predictor de saltos.
- Seleccionar la siguiente dirección.
- Mantener el PC durante un stall.

El PC deberá inicializarse en cero durante el reset.

La corrección de una predicción incorrecta tendrá
prioridad sobre una detención del pipeline.

### 5.2 Instruction Decode (ID)

Esta etapa será responsable de interpretar la
instrucción obtenida.

Funciones:

- Identificar el opcode.
- Extraer funct3 y funct7.
- Identificar rs1, rs2 y rd.
- Leer los operandos del banco de registros.
- Generar el inmediato de 32 bits.
- Generar las señales de control.
- Identificar los registros fuente utilizados.

El banco de registros tendrá dos puertos de
lectura y un puerto de escritura.

Las lecturas serán combinacionales.

Las escrituras se realizarán en el flanco positivo
del reloj.

Se implementará un bypass de WB hacia ID para
resolver coincidencias de lectura y escritura
del mismo registro durante un ciclo.

### 5.3 Execution (EX)

Esta etapa será responsable de ejecutar las
operaciones aritméticas, lógicas y de comparación.

Funciones:

- Seleccionar los operandos de la ALU.
- Aplicar forwarding cuando corresponda.
- Ejecutar operaciones aritméticas y lógicas.
- Calcular direcciones de memoria.
- Evaluar las condiciones de los saltos.
- Calcular la dirección de destino.
- Verificar la predicción realizada en IF.

Las condiciones de los branches serán evaluadas
mediante las funciones de comparación de la ALU.

Se utilizará un sumador dedicado para el cálculo
de direcciones de salto y de AUIPC.

Para JALR se calculará rs1 + inmediato y se
forzará el bit menos significativo a cero.

### 5.4 Memory Access (MEM)

Esta etapa será responsable de realizar las
operaciones de acceso a memoria de datos.

Funciones:

- Leer bytes, halfwords y words.
- Escribir bytes, halfwords y words.
- Realizar extensión de signo.
- Realizar extensión con ceros.
- Controlar los bytes habilitados para escritura.

Las instrucciones que no utilicen memoria
continuarán hacia la siguiente etapa.

### 5.5 Write Back (WB)

Esta etapa será responsable de escribir el
resultado final en el banco de registros.

Se utilizará un multiplexor de cuatro entradas
para seleccionar entre:

- Resultado de la ALU.
- Resultado de memoria.
- PC + 4.
- Resultado de AUIPC.

La escritura solamente se realizará cuando
la instrucción sea válida, RegWrite esté activo
y el registro destino sea diferente de x0.

---

## 6. Registros de segmentación

Los registros de segmentación almacenarán
la información necesaria para las etapas
posteriores.

### 6.1 Registro IF/ID

Información almacenada:

- Instrucción.
- PC.
- PC + 4.
- Siguiente PC predicho.
- Estado de predicción.
- Señal de validez.

Deberá soportar retención y flush.

### 6.2 Registro ID/EX

Información almacenada:

- PC.
- PC + 4.
- Valores de rs1 y rs2.
- Identificadores de rs1 y rs2.
- Identificador de rd.
- Inmediato extendido.
- Señales de control.
- Información de predicción.
- Señal de validez.

Deberá permitir la inserción de burbujas.

### 6.3 Registro EX/MEM

Información almacenada:

- Resultado de la ALU.
- Resultado de AUIPC.
- Dato de escritura en memoria.
- Registro destino.
- PC + 4.
- Señales de control de memoria.
- Señales de control de Write Back.
- Señal de validez.

### 6.4 Registro MEM/WB

Información almacenada:

- Resultado de la ALU.
- Dato leído desde memoria.
- Resultado de AUIPC.
- PC + 4.
- Registro destino.
- Señales de control de Write Back.
- Señal de validez.

---

## 7. Conjunto de instrucciones

El procesador implementará un subconjunto de
37 instrucciones de la ISA RV32I.

### 7.1 Instrucciones tipo R

| Instrucción | Operación |
|---|---|
| ADD | Suma |
| SUB | Resta |
| SLL | Desplazamiento lógico izquierdo |
| SLT | Comparación menor con signo |
| SLTU | Comparación menor sin signo |
| XOR | OR exclusivo |
| SRL | Desplazamiento lógico derecho |
| SRA | Desplazamiento aritmético derecho |
| OR | OR lógico |
| AND | AND lógico |

### 7.2 Instrucciones tipo I

| Instrucción | Operación |
|---|---|
| ADDI | Suma inmediata |
| SLTI | Comparación inmediata con signo |
| SLTIU | Comparación inmediata sin signo |
| XORI | XOR inmediato |
| ORI | OR inmediato |
| ANDI | AND inmediato |
| SLLI | Desplazamiento lógico izquierdo |
| SRLI | Desplazamiento lógico derecho |
| SRAI | Desplazamiento aritmético derecho |
| LB | Carga de byte con signo |
| LH | Carga de halfword con signo |
| LW | Carga de word |
| LBU | Carga de byte sin signo |
| LHU | Carga de halfword sin signo |
| JALR | Salto indirecto con enlace |

### 7.3 Instrucciones tipo S

| Instrucción | Operación |
|---|---|
| SB | Almacenar byte |
| SH | Almacenar halfword |
| SW | Almacenar word |

### 7.4 Instrucciones tipo B

| Instrucción | Operación |
|---|---|
| BEQ | Salto si son iguales |
| BNE | Salto si son diferentes |
| BLT | Menor que con signo |
| BGE | Mayor o igual con signo |
| BLTU | Menor que sin signo |
| BGEU | Mayor o igual sin signo |

### 7.5 Instrucciones tipo U

| Instrucción | Operación |
|---|---|
| LUI | Cargar inmediato superior |
| AUIPC | Sumar inmediato superior al PC |

### 7.6 Instrucciones tipo J

| Instrucción | Operación |
|---|---|
| JAL | Salto directo con enlace |

Las instrucciones no soportadas serán invalidadas
sin producir modificaciones en registros o memoria.

Este comportamiento corresponde a una simplificación
del proyecto y no a una implementación completa
del mecanismo de excepciones de RISC-V.

---

## 8. Arquitectura del Control Path

La unidad de control interpretará el opcode,
funct3 y funct7 de cada instrucción.

Generará las señales necesarias para controlar
las diferentes etapas del procesador.

### 8.1 Señales principales

| Señal | Función |
|---|---|
| RegWrite | Habilitar escritura de registros |
| MemRead | Habilitar lectura de memoria |
| MemWrite | Habilitar escritura de memoria |
| ALUSrc | Seleccionar segundo operando |
| ALUControl | Seleccionar operación de ALU |
| ResultSrc | Seleccionar resultado de WB |
| Branch | Identificar salto condicional |
| Jump | Identificar salto incondicional |
| ImmSrc | Seleccionar formato de inmediato |
| PCWrite | Habilitar actualización del PC |
| Stall | Detener avance de una etapa |
| Flush | Invalidar instrucciones |
| ForwardA | Seleccionar primer operando |
| ForwardB | Seleccionar segundo operando |
| Valid | Identificar instrucción válida |

Las señales de control deberán avanzar junto
con la instrucción correspondiente a través
de los registros de segmentación.

---

## 9. Gestión de riesgos del pipeline

### 9.1 Riesgos estructurales

Se utilizarán memorias independientes para
instrucciones y datos.

Esto permitirá realizar simultáneamente una
lectura de instrucciones y un acceso a datos.

### 9.2 Riesgos de datos

El procesador deberá resolver dependencias
de tipo RAW entre instrucciones.

Ejemplo:

    ADD x5, x1, x2
    SUB x6, x5, x3

La segunda instrucción requiere un resultado
que todavía puede no estar disponible en el
banco de registros.

### 9.3 Forwarding Unit

La unidad de adelantamiento permitirá utilizar
resultados provenientes de etapas posteriores
sin esperar su escritura en el banco de registros.

Las fuentes de adelantamiento serán:

- Registro EX/MEM.
- Registro MEM/WB.

La unidad comparará los registros fuente de EX
con los registros destino de etapas posteriores.

Se verificará que:

- La instrucción productora sea válida.
- RegWrite esté habilitado.
- El registro destino sea diferente de x0.
- El resultado se encuentre disponible.

EX/MEM tendrá prioridad sobre MEM/WB cuando
ambos contengan un resultado para el mismo
registro destino.

Los resultados de instrucciones load no podrán
adelantarse desde EX/MEM antes de ser leídos.

El forwarding deberá cubrir los operandos
aritméticos, las comparaciones de branches,
la dirección de JALR y los datos de stores.

### 9.4 Hazard Detection Unit

La unidad detectará dependencias que no puedan
resolverse inmediatamente mediante forwarding.

Ejemplo:

    LW  x5, 0(x1)
    ADD x6, x5, x2

Ante un riesgo load-use:

- Se mantendrá el PC.
- Se mantendrá el registro IF/ID.
- Se insertará una burbuja en ID/EX.
- Las instrucciones anteriores continuarán.

La detección deberá considerar únicamente los
registros fuente realmente utilizados por
la instrucción dependiente.

Con una memoria de lectura combinacional,
este riesgo requerirá un ciclo de stall.

### 9.5 Riesgos de control

Los saltos pueden modificar la secuencia
de instrucciones del procesador.

Los saltos serán resueltos en la etapa EX.

Cuando la dirección real sea diferente de la
dirección predicha, se deberá:

- Actualizar el PC con la dirección correcta.
- Invalidar el contenido de IF/ID.
- Invalidar el siguiente contenido de ID/EX.
- Permitir que las instrucciones anteriores
  continúen normalmente.

---

## 10. Branch Prediction Unit

### 10.1 Tipo de predictor

Se utilizará un predictor dinámico basado
en contadores saturados de dos bits.

La tabla BHT tendrá inicialmente 64 entradas.

Cada entrada almacenará un contador de dos bits.

El índice se obtendrá de los bits PC[7:2].

### 10.2 Estados del predictor

| Estado | Significado | Predicción |
|---|---|---|
| 00 | Fuertemente no tomado | No tomado |
| 01 | Débilmente no tomado | No tomado |
| 10 | Débilmente tomado | Tomado |
| 11 | Fuertemente tomado | Tomado |

Todos los contadores se inicializarán en 01.

### 10.3 Actualización

Cuando un branch válido sea resuelto en EX:

- Si el salto fue tomado, el contador aumentará.
- Si no fue tomado, el contador disminuirá.
- El contador se saturará entre 00 y 11.

La actualización utilizará el PC del branch
resuelto, no el PC actual de Instruction Fetch.

### 10.4 Predicción

La etapa IF identificará las instrucciones
de salto condicional mediante su opcode.

Si la predicción indica salto tomado, se
calculará el destino mediante PC + inmediato B.

Si la predicción indica salto no tomado,
se seleccionará PC + 4.

La instrucción JAL podrá predecirse directamente
mediante PC + inmediato J.

La instrucción JALR utilizará inicialmente PC + 4
como dirección especulativa y será corregida en EX
cuando corresponda.

La dirección predicha viajará junto con la
instrucción hasta la etapa EX.

No se implementará una tabla BTB en esta versión.

### 10.5 Predicción incorrecta

La dirección predicha será comparada con la
dirección real calculada en EX.

Si las direcciones son diferentes, se realizará
la corrección del PC y el flush correspondiente.

La corrección tendrá prioridad sobre el stall.

---

## 11. Arquitectura de memoria

### 11.1 Memoria de instrucciones

- Capacidad: 4096 bytes.
- Organización: 1024 palabras de 32 bits.
- Lectura combinacional.
- Direccionamiento por bytes.
- Instrucciones alineadas a cuatro bytes.
- Carga del programa desde un archivo hexadecimal
  mediante el entorno de verificación.

Rango de direcciones:

    0x00000000 - 0x00000FFF

### 11.2 Memoria de datos

- Capacidad: 4096 bytes.
- Direccionamiento por bytes.
- Organización little-endian.
- Lectura combinacional.
- Escritura en el flanco positivo del reloj.
- Accesos de 8, 16 y 32 bits.

Rango de direcciones:

    0x00000000 - 0x00000FFF

Las memorias de instrucciones y datos utilizarán
espacios independientes.

### 11.3 Alineación

Los accesos deberán cumplir:

- Byte: cualquier dirección válida.
- Halfword: dirección múltiplo de 2.
- Word: dirección múltiplo de 4.

No se soportarán accesos desalineados.

### 11.4 Extensión de datos

Las instrucciones LB y LH realizarán
extensión de signo.

Las instrucciones LBU y LHU realizarán
extensión con ceros.

La instrucción LW devolverá los 32 bits
de la palabra almacenada.

### 11.5 Orden de bytes

Se utilizará little-endian.

Ejemplo de almacenamiento de 0x12345678:

| Dirección | Contenido |
|---|---|
| A + 0 | 0x78 |
| A + 1 | 0x56 |
| A + 2 | 0x34 |
| A + 3 | 0x12 |

---

## 12. Arquitectura de reloj y reset

### 12.1 Reloj

El procesador utilizará una señal externa de reloj.

Los elementos secuenciales se actualizarán
en el flanco positivo.

No se utilizarán relojes derivados ni
divisores de frecuencia.

### 12.2 Reset

El reset será asíncrono y activo en bajo.

Durante el reset:

- El PC será inicializado en cero.
- Los registros generales serán inicializados en cero.
- Los registros de segmentación serán invalidados.
- Los contadores del predictor serán inicializados
  en el estado 01.
- Las escrituras en registros y memoria
  permanecerán deshabilitadas.

El reset no borrará las memorias de instrucciones
ni de datos.

### 12.3 Prioridades de control

La prioridad de actualización del PC será:

1. Reset.
2. Corrección de salto.
3. Stall.
4. Dirección predicha o PC + 4.

---

## 13. Interfaces externas

El módulo principal tendrá las siguientes
entradas externas:

| Puerto | Dirección | Bits | Descripción |
|---|---|---|---|
| i_clk | Entrada | 1 | Reloj |
| i_rst_n | Entrada | 1 | Reset activo en bajo |

No se requieren periféricos externos.

Las señales internas serán observadas mediante
el entorno de simulación.

Las interfaces detalladas de cada módulo serán
definidas en la descripción de arquitectura
de componentes antes de implementar el RTL.

---

## 14. Escenarios de error

El diseño no implementará un sistema completo
de excepciones e interrupciones.

Para efectos de este proyecto:

- Las instrucciones no soportadas serán invalidadas.
- Los accesos desalineados serán rechazados.
- Los accesos fuera del rango de memoria
  serán rechazados.
- Las operaciones rechazadas no modificarán
  registros ni memoria.
- Las direcciones de salto deberán estar
  alineadas a cuatro bytes.

El entorno de verificación deberá identificar
y reportar estos escenarios.

Los destinos de salto inválidos se considerarán
errores del programa de prueba.

No se deberá asumir compatibilidad completa
con el manejo de excepciones de la ISA RV32I.

---

## 15. Estrategia de verificación

### 15.1 Verificación individual

Cada módulo deberá verificarse mediante un
testbench independiente.

Los testbenches serán desarrollados a partir
de los requerimientos de esta especificación,
no únicamente del código RTL generado.

### 15.2 Verificación de integración

Se realizarán pruebas de:

- Ejecución de instrucciones aritméticas.
- Ejecución de instrucciones lógicas.
- Operaciones de memoria.
- Saltos condicionales.
- Saltos incondicionales.
- Dependencias de datos.
- Forwarding desde EX/MEM.
- Forwarding desde MEM/WB.
- Dependencias load-use.
- Predicciones correctas.
- Predicciones incorrectas.
- Funcionamiento del reset.
- Protección del registro x0.

### 15.3 Criterios de aceptación

| Prueba | Resultado esperado |
|---|---|
| Reset | PC igual a cero |
| Escritura en x0 | x0 permanece en cero |
| ADD | Resultado aritmético correcto |
| LW | Lectura correcta de 32 bits |
| SW | Escritura correcta de 32 bits |
| LB | Extensión de signo correcta |
| LBU | Extensión con ceros correcta |
| Forwarding | Resultado correcto sin stall innecesario |
| Load-use | Inserción de una burbuja |
| Branch correcto | Sin flush por predicción |
| Branch incorrecto | Corrección del PC y flush |
| Predictor | Saturación correcta de contadores |
| Instrucción invalidada | Sin efectos secundarios |

### 15.4 Evidencias

Las simulaciones deberán generar:

- Resultados de pruebas.
- Archivos de formas de onda VCD.
- Capturas de GTKWave.
- Comparaciones entre resultados esperados
  y resultados obtenidos.

---

## 16. Herramientas de desarrollo

- Visual Studio Code.
- SystemVerilog.
- Icarus Verilog 12.0.
- VVP.
- GTKWave.
- Git.
- GitHub.
- Draw.io para diagramas.

EDA Playground podrá utilizarse como herramienta
alternativa de simulación.

---

## 17. Trazabilidad de requerimientos

| Requerimiento | Componente | Verificación |
|---|---|---|
| RF-01 | Control y datapath | Pruebas ISA |
| RF-02 | Pipeline registers | Prueba de integración |
| RF-03 | Register file | Prueba x0 |
| RF-04 | ALU | Testbench ALU |
| RF-05 | Data memory | Testbench memoria |
| RF-06 | EX stage | Pruebas de saltos |
| RF-07 | Hazard detection | Pruebas RAW |
| RF-08 | Forwarding unit | Pruebas de forwarding |
| RF-09 | Branch predictor | Testbench predictor |
| RF-10 | Flush logic | Prueba de predicción |
| RF-11 | Stall logic | Prueba load-use |
| RF-12 | Valid signals | Pruebas de invalidación |

---

## 18. Extensiones futuras

- Implementación física en FPGA.
- Incorporación de memorias caché.
- Extensión RV32M.
- Sistema de interrupciones.
- Branch Target Buffer.
- Predictores de mayor complejidad.
- Incorporación de periféricos externos.
- Medición del rendimiento mediante CPI.

---

## 19. Referencias

- RISC-V International. RISC-V Instruction Set
  Manual, Volume I: Unprivileged Architecture.

- Capítulo 4 del libro de referencia del curso
  Organización de Computadoras.

- Diseño de un microprocesador RISC-V asistido
  por inteligencia artificial, video 1.
  https://youtu.be/MU4BCcaXNXI

- Diseño de un microprocesador RISC-V asistido
  por inteligencia artificial, video 2.
  https://youtu.be/aPABk21tXnA

- Enunciado del Proyecto Corto 03.

---

## 20. Historial de versiones

| Versión | Descripción |
|---|---|
| 1.0 | Especificación inicial de arquitectura |
