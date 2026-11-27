module if_stage (
    input logic i_clk,
    input logic i_rst_n,

    input logic i_stall_pc,
    input logic i_stall_if_id,
    input logic i_flush_if_id,

    input logic i_redirect_pc,
    input logic i_predict_taken,

    input logic [31:0] i_correct_pc,

    output logic [31:0] o_fetch_pc,

    output logic [31:0] o_instr,
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_predicted_pc,

    output logic o_predicted_taken,
    output logic o_valid
);

    // Senales internas
    logic [31:0] pc;
    logic [31:0] next_pc;
    logic [31:0] pc_plus4;

    logic [31:0] instruction;
    logic instruction_valid;

    logic [31:0] immediate;
    logic [31:0] target_pc;

    logic [31:0] predicted_pc;
    logic predicted_taken;

    logic [6:0] opcode;

    logic is_branch;
    logic is_jal;
    logic pc_enable;

    // PC disponible para el Branch Predictor
    assign o_fetch_pc = pc;

    // Predecodificacion
    assign opcode = instruction[6:0];

    assign is_branch =
        instruction_valid &&
        (opcode == 7'b1100011);

    assign is_jal =
        instruction_valid &&
        (opcode == 7'b1101111);

    // La correccion tiene prioridad sobre stall
    assign pc_enable =
        i_redirect_pc || !i_stall_pc;

    // Registro del PC
    register #(
        .WIDTH(32)
    ) pc_register (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(pc_enable),
        .i_clear(1'b0),
        .i_d(next_pc),
        .o_q(pc)
    );

    // Calcular PC + 4
    adder #(
        .WIDTH(32)
    ) pc_adder (
        .i_a(pc),
        .i_b(32'd4),
        .o_sum(pc_plus4)
    );

    // Memoria de instrucciones
    instruction_memory imem (
        .i_addr(pc),
        .o_instr(instruction),
        .o_valid(instruction_valid)
    );

    // Generar inmediato B o J
    immediate_generator imm_gen (
        .i_instr(instruction),
        .o_imm(immediate)
    );

    // Calcular destino del salto
    adder #(
        .WIDTH(32)
    ) target_adder (
        .i_a(pc),
        .i_b(immediate),
        .o_sum(target_pc)
    );

    // Determinar si se predice un salto
    assign predicted_taken =
        is_jal ||
        (is_branch && i_predict_taken);

    // Seleccionar PC predicho
    mux2 #(
        .WIDTH(32)
    ) prediction_mux (
        .i_d0(pc_plus4),
        .i_d1(target_pc),
        .i_sel(predicted_taken),
        .o_y(predicted_pc)
    );

    // Seleccionar PC normal o corregido
    mux2 #(
        .WIDTH(32)
    ) redirect_mux (
        .i_d0(predicted_pc),
        .i_d1(i_correct_pc),
        .i_sel(i_redirect_pc),
        .o_y(next_pc)
    );

    // Registro de segmentacion IF/ID
    if_id_reg if_id (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_en(!i_stall_if_id),
        .i_flush(i_flush_if_id || i_redirect_pc),

        .i_instr(instruction),
        .i_pc(pc),
        .i_pc_plus4(pc_plus4),
        .i_predicted_pc(predicted_pc),
        .i_predicted_taken(predicted_taken),
        .i_valid(instruction_valid),

        .o_instr(o_instr),
        .o_pc(o_pc),
        .o_pc_plus4(o_pc_plus4),
        .o_predicted_pc(o_predicted_pc),
        .o_predicted_taken(o_predicted_taken),
        .o_valid(o_valid)
    );

endmodule