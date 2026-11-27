# Procesador RV32I con Pipeline

**Tecnológico de Costa Rica**

**Proyecto Corto 03 — Arquitectura de Computadores**

## 1. Descripción del proyecto

Implementación de un procesador RISC-V RV32I de 32 bits mediante SystemVerilog, utilizando una arquitectura segmentada de cinco etapas.

El procesador incorpora mecanismos de detección de riesgos, adelantamiento de datos (Forwarding) y predicción dinámica de saltos (Branch Prediction), con el objetivo de resolver las dependencias entre instrucciones y permitir su ejecución segmentada.

## 2. Características principales

- Arquitectura RV32I de 32 bits.
- Pipeline de cinco etapas: IF, ID, EX, MEM y WB.
- Implementación de 37 instrucciones.
- 25 módulos SystemVerilog.
- Banco de 32 registros de 32 bits.
- Memorias independientes de instrucciones y datos.
- Capacidad de 4 KiB por memoria.
- Organización Little Endian.
- Forwarding desde EX/MEM y MEM/WB.
- Detección de dependencias Load-Use.
- Predictor dinámico de saltos.
- BHT de 64 entradas con contadores saturantes de dos bits.
- Recuperación ante predicciones incorrectas.
- Reset asíncrono activo en bajo.
- Verificación funcional mediante testbenches automatizados.

## 3. Arquitectura del procesador

El procesador se encuentra organizado en cinco etapas:

| Etapa | Nombre | Función |
|---|---|---|
| IF | Instruction Fetch | Búsqueda de instrucciones y predicción del siguiente PC. |
| ID | Instruction Decode | Decodificación y lectura del banco de registros. |
| EX | Execute | Operaciones de ALU, forwarding y resolución de saltos. |
| MEM | Memory Access | Lectura y escritura de memoria de datos. |
| WB | Write Back | Escritura de resultados en el banco de registros. |

Entre las etapas se encuentran cuatro registros de segmentación: IF/ID, ID/EX, EX/MEM y MEM/WB.

Los diagramas completos de arquitectura se encuentran en [docs/diagrams](docs/diagrams).

## 4. Instrucciones implementadas

| Categoría | Instrucciones |
|---|---|
| Tipo R | ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND |
| Tipo I | ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI |
| Load | LB, LH, LW, LBU, LHU |
| Store | SB, SH, SW |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU |
| Tipo U | LUI, AUIPC |
| Jump | JAL, JALR |

Total: 37 instrucciones.

## 5. Organización del repositorio

```text
Proyecto_Corto_03/
├── docs/
│   ├── design_intent.md
│   ├── architecture_specification.md
│   ├── module_interfaces.md
│   ├── traceability_matrix.md
│   ├── verification_report.md
│   ├── architecture_review.md
│   └── diagrams/
├── rtl/
│   ├── common/
│   ├── control/
│   ├── datapath/
│   ├── pipeline/
│   ├── stages/
│   └── rv32i_pipeline.sv
├── testbench/
├── programs/
├── results/
│   └── evidence/
├── scripts/
│   └── run_all_tests.ps1
├── .gitignore
└── README.md
```

## 6. Herramientas utilizadas

| Herramienta | Aplicación |
|---|---|
| SystemVerilog | Descripción de hardware |
| Icarus Verilog | Compilación y simulación |
| VVP | Ejecución de testbenches |
| GTKWave | Visualización de formas de onda |
| Visual Studio Code | Desarrollo del código |
| Draw.io | Diagramas de arquitectura |
| Git y GitHub | Control de versiones |

## 7. Instrucciones de ejecución

### 7.1. Requisitos

Tener instaladas las siguientes herramientas:

- Git.
- Icarus Verilog.
- GTKWave.
- PowerShell.

### 7.2. Clonar el repositorio

```powershell
git clone https://github.com/FabianChaverriV/Proyecto_Corto_03.git
cd Proyecto_Corto_03
```

### 7.3. Compilar el procesador y su testbench

```powershell
New-Item -ItemType Directory -Force -Path results

$rtl_files = Get-ChildItem -Path rtl -Recurse -Filter *.sv | ForEach-Object { $_.FullName }

iverilog -g2012 -s tb_rv32i_pipeline -o results/rv32i_pipeline.vvp $rtl_files testbench/tb_rv32i_pipeline.sv
```

### 7.4. Ejecutar la simulación

```powershell
vvp results/rv32i_pipeline.vvp
```

### 7.5. Visualizar las formas de onda

```powershell
gtkwave results/rv32i_pipeline.vcd
```

### 7.6. Ejecutar todas las pruebas

Desde el directorio principal del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run_all_tests.ps1
```

## 8. Resultados de verificación

| Prueba de integración | Comprobaciones | Resultado reportado |
|---|---:|---|
| Integración general | 20 | Aprobado |
| Branch Prediction | 15 | Aprobado |
| Forwarding | 22 | Aprobado |
| Hazard Detection | 22 | Aprobado |
| JAL y JALR | 81 | Aprobado |
| Accesos a memoria | 35 | Aprobado |
| Conjunto de instrucciones | 54 | Aprobado |
| **Total** | **249** | **Aprobado** |

Las comprobaciones de integración son adicionales a las pruebas individuales de los módulos.

## 9. Evidencias de simulación

### Integración general

![Integración general](results/evidence/01_integration.png)

### Predicción de saltos

![Branch Prediction](results/evidence/02_branch_prediction.png)

### Forwarding

![Forwarding](results/evidence/03_forwarding.png)

### Detección de riesgos

![Hazard Detection](results/evidence/04_hazard.png)

### Saltos JAL y JALR

![JAL y JALR](results/evidence/05_jump.png)

### Accesos a memoria

![Memoria](results/evidence/06_memory.png)

### Conjunto de instrucciones

![RV32I](results/evidence/07_instruction_set.png)

### Operaciones de control

![Operaciones de control](results/evidence/08_instruction_set_control.png)

## 10. Documentación

| Documento | Descripción |
|---|---|
| [Intención de diseño](docs/design_intent.md) | Objetivos y comportamiento funcional. |
| [Especificación de arquitectura](docs/architecture_specification.md) | Definición detallada del procesador. |
| [Interfaces de módulos](docs/module_interfaces.md) | Entradas, salidas y conexiones. |
| [Diagramas](docs/diagrams) | Representación gráfica de la arquitectura. |
| [Matriz de trazabilidad](docs/traceability_matrix.md) | Relación entre requisitos, módulos y pruebas. |
| [Informe de verificación](docs/verification_report.md) | Metodología, resultados y evidencias. |
| [Revisión de arquitectura](docs/architecture_review.md) | Decisiones y ajustes de diseño. |

## 11. Limitaciones

El procesador fue desarrollado con fines académicos y su verificación corresponde a simulaciones funcionales RTL.

No contempla interrupciones, excepciones, memoria caché, periféricos externos ni ejecución fuera de orden.

No se realizó una implementación física sobre FPGA ni una certificación exhaustiva de conformidad con el estándar RV32I.

## 12. Metodología de desarrollo

El proyecto se desarrolló mediante una metodología incremental basada en la definición de requisitos, especificación de arquitectura, implementación modular, verificación individual e integración del sistema.

Se utilizó inteligencia artificial como herramienta de apoyo durante el diseño, la generación de código, la elaboración de testbenches y la documentación. Los resultados fueron comprobados mediante simulaciones locales y análisis de formas de onda.

## 13. Autores

Estudiantes:

- [Fabián Chaverri Vargas]
- [Adonay Palencia Molina]
- [Kevin Bogantes Durán]

Tecnológico de Costa Rica.

II Semestre, 2026.