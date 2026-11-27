module id_stage (
    input logic i_clk,
    input logic i_rst_n,
    input logic i_flush_id_ex,

    // Entradas desde Write Back
    input logic i_wb_we,
    input logic [4:0] i_wb_rd,
    input logic [31:0] i_wb_data,

    // Entradas desde IF/ID
    input logic [31:0] i_instr,
    input logic [31:0] i_pc,
    input logic [31:0] i_pc_plus4,
    input logic [31:0] i_predicted_pc,
    input logic i_predicted_taken,
    input logic i_valid,

    // Salidas hacia Hazard Detection Unit
    output logic o_id_valid,
    output logic o_id_uses_rs1,
    output logic o_id_uses_rs2,
    output logic [4:0] o_id_rs1,
    output logic [4:0] o_id_rs2,

    // Salidas ID/EX
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_predicted_pc,
    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data,
    output logic [31:0] o_imm,

    output logic [4:0] o_rs1,
    output logic [4:0] o_rs2,
    output logic [4:0] o_rd,

    output logic o_valid,
    output logic o_predicted_taken,
    output logic o_uses_rs1,
    output logic o_uses_rs2,
    output logic o_reg_write,
    output logic o_mem_read,
    output logic o_mem_write,
    output logic o_mem_unsigned,
    output logic o_alu_src_imm,
    output logic o_branch,

    output logic [3:0] o_alu_op,
    output logic [2:0] o_funct3,
    output logic [1:0] o_result_src,
    output logic [1:0] o_mem_size,
    output logic [1:0] o_jump
);

    // Campos de la instruccion
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;
    logic [2:0] funct3;

    // Datos del Register File
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;

    // Inmediato
    logic [31:0] immediate;

    // Senales de control
    logic legal;
    logic uses_rs1;
    logic uses_rs2;
    logic reg_write;
    logic mem_read;
    logic mem_write;
    logic mem_unsigned;
    logic alu_src_imm;
    logic branch;

    logic [3:0] alu_op;
    logic [1:0] result_src;
    logic [1:0] mem_size;
    logic [1:0] jump;

    logic decoded_valid;

    // Extraer campos
    assign rs1 = i_instr[19:15];
    assign rs2 = i_instr[24:20];
    assign rd = i_instr[11:7];
    assign funct3 = i_instr[14:12];

    // Validar instruccion
    assign decoded_valid =
        i_rst_n && i_valid && legal;

    // Informacion para deteccion de riesgos
    assign o_id_valid = decoded_valid;
    assign o_id_uses_rs1 = decoded_valid && uses_rs1;
    assign o_id_uses_rs2 = decoded_valid && uses_rs2;

    assign o_id_rs1 = rs1;
    assign o_id_rs2 = rs2;

    // Unidad de control
    control_unit ctrl (
        .i_instr(i_instr),

        .o_legal(legal),
        .o_uses_rs1(uses_rs1),
        .o_uses_rs2(uses_rs2),
        .o_reg_write(reg_write),
        .o_mem_read(mem_read),
        .o_mem_write(mem_write),
        .o_mem_unsigned(mem_unsigned),
        .o_alu_src_imm(alu_src_imm),
        .o_branch(branch),

        .o_alu_op(alu_op),
        .o_result_src(result_src),
        .o_mem_size(mem_size),
        .o_jump(jump)
    );

    // Banco de registros
    register_file rf (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_we(i_wb_we),
        .i_rd(i_wb_rd),
        .i_wdata(i_wb_data),

        .i_rs1(rs1),
        .i_rs2(rs2),

        .o_rdata1(rs1_data),
        .o_rdata2(rs2_data)
    );

    // Generador de inmediatos
    immediate_generator imm_gen (
        .i_instr(i_instr),
        .o_imm(immediate)
    );

    // Registro de segmentacion ID/EX
    id_ex_reg id_ex (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_en(1'b1),
        .i_flush(i_flush_id_ex || !decoded_valid),

        // Entradas de datos
        .i_pc(i_pc),
        .i_pc_plus4(i_pc_plus4),
        .i_predicted_pc(i_predicted_pc),

        .i_rs1_data(rs1_data),
        .i_rs2_data(rs2_data),
        .i_imm(immediate),

        .i_rs1(rs1),
        .i_rs2(rs2),
        .i_rd(rd),

        // Entradas de control
        .i_valid(decoded_valid),
        .i_predicted_taken(i_predicted_taken),
        .i_uses_rs1(uses_rs1),
        .i_uses_rs2(uses_rs2),
        .i_reg_write(reg_write),
        .i_mem_read(mem_read),
        .i_mem_write(mem_write),
        .i_mem_unsigned(mem_unsigned),
        .i_alu_src_imm(alu_src_imm),
        .i_branch(branch),

        .i_alu_op(alu_op),
        .i_funct3(funct3),
        .i_result_src(result_src),
        .i_mem_size(mem_size),
        .i_jump(jump),

        // Salidas de datos
        .o_pc(o_pc),
        .o_pc_plus4(o_pc_plus4),
        .o_predicted_pc(o_predicted_pc),

        .o_rs1_data(o_rs1_data),
        .o_rs2_data(o_rs2_data),
        .o_imm(o_imm),

        .o_rs1(o_rs1),
        .o_rs2(o_rs2),
        .o_rd(o_rd),

        // Salidas de control
        .o_valid(o_valid),
        .o_predicted_taken(o_predicted_taken),
        .o_uses_rs1(o_uses_rs1),
        .o_uses_rs2(o_uses_rs2),
        .o_reg_write(o_reg_write),
        .o_mem_read(o_mem_read),
        .o_mem_write(o_mem_write),
        .o_mem_unsigned(o_mem_unsigned),
        .o_alu_src_imm(o_alu_src_imm),
        .o_branch(o_branch),

        .o_alu_op(o_alu_op),
        .o_funct3(o_funct3),
        .o_result_src(o_result_src),
        .o_mem_size(o_mem_size),
        .o_jump(o_jump)
    );

endmodule