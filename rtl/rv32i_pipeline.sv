module rv32i_pipeline (
    input logic i_clk,
    input logic i_rst_n
);

    // =========================================
    // Instruction Fetch
    // =========================================

    logic [31:0] fetch_pc;

    // IF/ID
    logic [31:0] if_id_instr;
    logic [31:0] if_id_pc;
    logic [31:0] if_id_pc_plus4;
    logic [31:0] if_id_predicted_pc;

    logic if_id_predicted_taken;
    logic if_id_valid;

    // =========================================
    // Instruction Decode
    // =========================================

    // Informacion para Hazard Detection
    logic id_valid;
    logic id_uses_rs1;
    logic id_uses_rs2;

    logic [4:0] id_rs1;
    logic [4:0] id_rs2;

    // ID/EX
    logic [31:0] id_ex_pc;
    logic [31:0] id_ex_pc_plus4;
    logic [31:0] id_ex_predicted_pc;
    logic [31:0] id_ex_rs1_data;
    logic [31:0] id_ex_rs2_data;
    logic [31:0] id_ex_imm;

    logic [4:0] id_ex_rs1;
    logic [4:0] id_ex_rs2;
    logic [4:0] id_ex_rd;

    logic id_ex_valid;
    logic id_ex_predicted_taken;
    logic id_ex_uses_rs1;
    logic id_ex_uses_rs2;
    logic id_ex_reg_write;
    logic id_ex_mem_read;
    logic id_ex_mem_write;
    logic id_ex_mem_unsigned;
    logic id_ex_alu_src_imm;
    logic id_ex_branch;

    logic [3:0] id_ex_alu_op;
    logic [2:0] id_ex_funct3;
    logic [1:0] id_ex_result_src;
    logic [1:0] id_ex_mem_size;
    logic [1:0] id_ex_jump;

    // =========================================
    // Execute
    // =========================================

    // EX/MEM
    logic [31:0] ex_mem_alu_result;
    logic [31:0] ex_mem_auipc_result;
    logic [31:0] ex_mem_store_data;
    logic [31:0] ex_mem_pc_plus4;

    logic [4:0] ex_mem_rd;

    logic ex_mem_valid;
    logic ex_mem_reg_write;
    logic ex_mem_mem_read;
    logic ex_mem_mem_write;
    logic ex_mem_mem_unsigned;

    logic [1:0] ex_mem_result_src;
    logic [1:0] ex_mem_mem_size;

    // Resolucion de saltos
    logic mispredict;
    logic [31:0] correct_pc;

    // Actualizacion del predictor
    logic update_valid;
    logic actual_taken;
    logic [31:0] update_pc;

    // =========================================
    // Memory Access
    // =========================================

    // MEM/WB
    logic [31:0] mem_wb_alu_result;
    logic [31:0] mem_wb_auipc_result;
    logic [31:0] mem_wb_load_data;
    logic [31:0] mem_wb_pc_plus4;

    logic [4:0] mem_wb_rd;

    logic mem_wb_valid;
    logic mem_wb_reg_write;

    logic [1:0] mem_wb_result_src;

    // =========================================
    // Write Back
    // =========================================

    logic wb_we;
    logic [4:0] wb_rd;
    logic [31:0] wb_data;

    // =========================================
    // Forwarding
    // =========================================

    logic [1:0] forward_a;
    logic [1:0] forward_b;

    logic [31:0] ex_forward_data;

    // =========================================
    // Hazard Detection
    // =========================================

    logic stall_pc;
    logic stall_if_id;

    logic flush_if_id;
    logic flush_id_ex;

    logic redirect_pc;

    // =========================================
    // Branch Predictor
    // =========================================

    logic predict_taken;

    // =========================================
    // ETAPA IF
    // =========================================

    if_stage if_unit (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_stall_pc(stall_pc),
        .i_stall_if_id(stall_if_id),
        .i_flush_if_id(flush_if_id),

        .i_redirect_pc(redirect_pc),
        .i_predict_taken(predict_taken),
        .i_correct_pc(correct_pc),

        .o_fetch_pc(fetch_pc),

        .o_instr(if_id_instr),
        .o_pc(if_id_pc),
        .o_pc_plus4(if_id_pc_plus4),
        .o_predicted_pc(if_id_predicted_pc),

        .o_predicted_taken(if_id_predicted_taken),
        .o_valid(if_id_valid)
    );

    // =========================================
    // ETAPA ID
    // =========================================

    id_stage id_unit (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_flush_id_ex(flush_id_ex),

        // Write Back
        .i_wb_we(wb_we),
        .i_wb_rd(wb_rd),
        .i_wb_data(wb_data),

        // IF/ID
        .i_instr(if_id_instr),
        .i_pc(if_id_pc),
        .i_pc_plus4(if_id_pc_plus4),
        .i_predicted_pc(if_id_predicted_pc),

        .i_predicted_taken(if_id_predicted_taken),
        .i_valid(if_id_valid),

        // Hazard Detection
        .o_id_valid(id_valid),
        .o_id_uses_rs1(id_uses_rs1),
        .o_id_uses_rs2(id_uses_rs2),
        .o_id_rs1(id_rs1),
        .o_id_rs2(id_rs2),

        // ID/EX
        .o_pc(id_ex_pc),
        .o_pc_plus4(id_ex_pc_plus4),
        .o_predicted_pc(id_ex_predicted_pc),

        .o_rs1_data(id_ex_rs1_data),
        .o_rs2_data(id_ex_rs2_data),
        .o_imm(id_ex_imm),

        .o_rs1(id_ex_rs1),
        .o_rs2(id_ex_rs2),
        .o_rd(id_ex_rd),

        .o_valid(id_ex_valid),
        .o_predicted_taken(id_ex_predicted_taken),
        .o_uses_rs1(id_ex_uses_rs1),
        .o_uses_rs2(id_ex_uses_rs2),
        .o_reg_write(id_ex_reg_write),
        .o_mem_read(id_ex_mem_read),
        .o_mem_write(id_ex_mem_write),
        .o_mem_unsigned(id_ex_mem_unsigned),
        .o_alu_src_imm(id_ex_alu_src_imm),
        .o_branch(id_ex_branch),

        .o_alu_op(id_ex_alu_op),
        .o_funct3(id_ex_funct3),
        .o_result_src(id_ex_result_src),
        .o_mem_size(id_ex_mem_size),
        .o_jump(id_ex_jump)
    );

    // =========================================
    // ETAPA EX
    // =========================================

    ex_stage ex_unit (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        // ID/EX
        .i_pc(id_ex_pc),
        .i_pc_plus4(id_ex_pc_plus4),
        .i_predicted_pc(id_ex_predicted_pc),

        .i_rs1_data(id_ex_rs1_data),
        .i_rs2_data(id_ex_rs2_data),
        .i_imm(id_ex_imm),

        .i_rs1(id_ex_rs1),
        .i_rs2(id_ex_rs2),
        .i_rd(id_ex_rd),

        .i_valid(id_ex_valid),
        .i_predicted_taken(id_ex_predicted_taken),
        .i_uses_rs1(id_ex_uses_rs1),
        .i_uses_rs2(id_ex_uses_rs2),
        .i_reg_write(id_ex_reg_write),
        .i_mem_read(id_ex_mem_read),
        .i_mem_write(id_ex_mem_write),
        .i_mem_unsigned(id_ex_mem_unsigned),
        .i_alu_src_imm(id_ex_alu_src_imm),
        .i_branch(id_ex_branch),

        .i_alu_op(id_ex_alu_op),
        .i_funct3(id_ex_funct3),
        .i_result_src(id_ex_result_src),
        .i_mem_size(id_ex_mem_size),
        .i_jump(id_ex_jump),

        // Forwarding
        .i_forward_a(forward_a),
        .i_forward_b(forward_b),

        .i_ex_forward_data(ex_forward_data),
        .i_wb_data(wb_data),

        // EX/MEM
        .o_alu_result(ex_mem_alu_result),
        .o_auipc_result(ex_mem_auipc_result),
        .o_store_data(ex_mem_store_data),
        .o_pc_plus4(ex_mem_pc_plus4),

        .o_rd(ex_mem_rd),

        .o_valid(ex_mem_valid),
        .o_reg_write(ex_mem_reg_write),
        .o_mem_read(ex_mem_mem_read),
        .o_mem_write(ex_mem_mem_write),
        .o_mem_unsigned(ex_mem_mem_unsigned),

        .o_result_src(ex_mem_result_src),
        .o_mem_size(ex_mem_mem_size),

        // Correccion de saltos
        .o_mispredict(mispredict),
        .o_correct_pc(correct_pc),

        // Branch Predictor
        .o_update_valid(update_valid),
        .o_actual_taken(actual_taken),
        .o_update_pc(update_pc)
    );

    // =========================================
    // ETAPA MEM
    // =========================================

    mem_stage mem_unit (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        // EX/MEM
        .i_alu_result(ex_mem_alu_result),
        .i_auipc_result(ex_mem_auipc_result),
        .i_store_data(ex_mem_store_data),
        .i_pc_plus4(ex_mem_pc_plus4),

        .i_rd(ex_mem_rd),

        .i_valid(ex_mem_valid),
        .i_reg_write(ex_mem_reg_write),
        .i_mem_read(ex_mem_mem_read),
        .i_mem_write(ex_mem_mem_write),
        .i_mem_unsigned(ex_mem_mem_unsigned),

        .i_result_src(ex_mem_result_src),
        .i_mem_size(ex_mem_mem_size),

        // MEM/WB
        .o_alu_result(mem_wb_alu_result),
        .o_auipc_result(mem_wb_auipc_result),
        .o_load_data(mem_wb_load_data),
        .o_pc_plus4(mem_wb_pc_plus4),

        .o_rd(mem_wb_rd),

        .o_valid(mem_wb_valid),
        .o_reg_write(mem_wb_reg_write),
        .o_result_src(mem_wb_result_src),

        // Forwarding
        .o_ex_forward_data(ex_forward_data)
    );

    // =========================================
    // ETAPA WB
    // =========================================

    wb_stage wb_unit (
        .i_rst_n(i_rst_n),

        // MEM/WB
        .i_alu_result(mem_wb_alu_result),
        .i_auipc_result(mem_wb_auipc_result),
        .i_load_data(mem_wb_load_data),
        .i_pc_plus4(mem_wb_pc_plus4),

        .i_rd(mem_wb_rd),

        .i_valid(mem_wb_valid),
        .i_reg_write(mem_wb_reg_write),
        .i_result_src(mem_wb_result_src),

        // Write Back
        .o_wb_we(wb_we),
        .o_wb_rd(wb_rd),
        .o_wb_data(wb_data)
    );

    // =========================================
    // FORWARDING UNIT
    // =========================================

    forwarding_unit forwarding (
        .i_rs1(id_ex_rs1),
        .i_rs2(id_ex_rs2),

        .i_valid(id_ex_valid),
        .i_uses_rs1(id_ex_uses_rs1),
        .i_uses_rs2(id_ex_uses_rs2),

        // EX/MEM
        .i_ex_rd(ex_mem_rd),
        .i_ex_valid(ex_mem_valid),
        .i_ex_reg_write(ex_mem_reg_write),
        .i_ex_mem_read(ex_mem_mem_read),

        // MEM/WB
        .i_wb_rd(mem_wb_rd),
        .i_wb_valid(mem_wb_valid),
        .i_wb_reg_write(mem_wb_reg_write),

        .o_forward_a(forward_a),
        .o_forward_b(forward_b)
    );

    // =========================================
    // HAZARD DETECTION UNIT
    // =========================================

    hazard_detection_unit hazard (
        .i_id_valid(id_valid),
        .i_id_uses_rs1(id_uses_rs1),
        .i_id_uses_rs2(id_uses_rs2),

        .i_id_rs1(id_rs1),
        .i_id_rs2(id_rs2),

        .i_ex_valid(id_ex_valid),
        .i_ex_mem_read(id_ex_mem_read),
        .i_ex_rd(id_ex_rd),

        .i_mispredict(mispredict),

        .o_stall_pc(stall_pc),
        .o_stall_if_id(stall_if_id),

        .o_flush_if_id(flush_if_id),
        .o_flush_id_ex(flush_id_ex),

        .o_redirect_pc(redirect_pc)
    );

    // =========================================
    // BRANCH PREDICTOR
    // =========================================

    branch_predictor predictor (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_fetch_pc(fetch_pc),

        .i_update_valid(update_valid),
        .i_update_pc(update_pc),
        .i_actual_taken(actual_taken),

        .o_predict_taken(predict_taken)
    );

endmodule