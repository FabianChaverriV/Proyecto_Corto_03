module ex_stage (
    input logic i_clk,
    input logic i_rst_n,

    // Entradas ID/EX
    input logic [31:0] i_pc,
    input logic [31:0] i_pc_plus4,
    input logic [31:0] i_predicted_pc,
    input logic [31:0] i_rs1_data,
    input logic [31:0] i_rs2_data,
    input logic [31:0] i_imm,

    input logic [4:0] i_rs1,
    input logic [4:0] i_rs2,
    input logic [4:0] i_rd,

    input logic i_valid,
    input logic i_predicted_taken,
    input logic i_uses_rs1,
    input logic i_uses_rs2,
    input logic i_reg_write,
    input logic i_mem_read,
    input logic i_mem_write,
    input logic i_mem_unsigned,
    input logic i_alu_src_imm,
    input logic i_branch,

    input logic [3:0] i_alu_op,
    input logic [2:0] i_funct3,
    input logic [1:0] i_result_src,
    input logic [1:0] i_mem_size,
    input logic [1:0] i_jump,

    // Forwarding
    input logic [1:0] i_forward_a,
    input logic [1:0] i_forward_b,

    input logic [31:0] i_ex_forward_data,
    input logic [31:0] i_wb_data,

    // Salidas EX/MEM
    output logic [31:0] o_alu_result,
    output logic [31:0] o_auipc_result,
    output logic [31:0] o_store_data,
    output logic [31:0] o_pc_plus4,

    output logic [4:0] o_rd,

    output logic o_valid,
    output logic o_reg_write,
    output logic o_mem_read,
    output logic o_mem_write,
    output logic o_mem_unsigned,

    output logic [1:0] o_result_src,
    output logic [1:0] o_mem_size,

    // Correccion de predicciones
    output logic o_mispredict,
    output logic [31:0] o_correct_pc,

    // Actualizacion del Branch Predictor
    output logic o_update_valid,
    output logic o_actual_taken,
    output logic [31:0] o_update_pc
);

    // Senales internas
    logic [31:0] operand_a;
    logic [31:0] operand_b;

    logic [31:0] alu_operand_b;
    logic [31:0] alu_result;

    logic [31:0] pc_imm;
    logic [31:0] jalr_target;

    logic branch_taken;
    logic [31:0] actual_next_pc;

    logic execution_valid;

    assign execution_valid = i_rst_n && i_valid;

    // Forwarding del primer operando
    mux3 #(
        .WIDTH(32)
    ) forward_mux_a (
        .i_d0(i_rs1_data),
        .i_d1(i_wb_data),
        .i_d2(i_ex_forward_data),
        .i_sel(i_forward_a),
        .o_y(operand_a)
    );

    // Forwarding del segundo operando
    mux3 #(
        .WIDTH(32)
    ) forward_mux_b (
        .i_d0(i_rs2_data),
        .i_d1(i_wb_data),
        .i_d2(i_ex_forward_data),
        .i_sel(i_forward_b),
        .o_y(operand_b)
    );

    // Seleccionar registro o inmediato
    mux2 #(
        .WIDTH(32)
    ) alu_src_mux (
        .i_d0(operand_b),
        .i_d1(i_imm),
        .i_sel(i_alu_src_imm),
        .o_y(alu_operand_b)
    );

    // Unidad aritmetica y logica
    alu execution_alu (
        .i_a(operand_a),
        .i_b(alu_operand_b),
        .i_alu_op(i_alu_op),
        .o_result(alu_result)
    );

    // Calcular PC + inmediato
    adder #(
        .WIDTH(32)
    ) target_adder (
        .i_a(i_pc),
        .i_b(i_imm),
        .o_sum(pc_imm)
    );

    // Comparar operandos de un branch
    branch_comparator comparator (
        .i_a(operand_a),
        .i_b(operand_b),
        .i_funct3(i_funct3),
        .o_taken(branch_taken)
    );

    // JALR: limpiar el bit menos significativo
    assign jalr_target =
        alu_result & 32'hFFFFFFFE;

    // Resolver direccion real siguiente
    always_comb begin

        actual_next_pc = i_pc_plus4;

        if (execution_valid) begin

            case (i_jump)

                // JAL
                2'b01:
                    actual_next_pc = pc_imm;

                // JALR
                2'b10:
                    actual_next_pc = jalr_target;

                // Branch o instruccion normal
                default: begin

                    if (i_branch && branch_taken)
                        actual_next_pc = pc_imm;

                end

            endcase

        end

    end

    // Detectar prediccion incorrecta
    assign o_mispredict =
        execution_valid &&
        (actual_next_pc != i_predicted_pc);

    assign o_correct_pc = actual_next_pc;

    // Actualizar BHT solamente para branches
    assign o_update_valid =
        execution_valid && i_branch;

    assign o_actual_taken =
        o_update_valid && branch_taken;

    assign o_update_pc = i_pc;

    // Registro EX/MEM
    ex_mem_reg ex_mem (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_en(1'b1),
        .i_flush(!execution_valid),

        .i_alu_result(alu_result),
        .i_auipc_result(pc_imm),
        .i_store_data(operand_b),
        .i_pc_plus4(i_pc_plus4),

        .i_rd(i_rd),

        .i_valid(execution_valid),
        .i_reg_write(i_reg_write),
        .i_mem_read(i_mem_read),
        .i_mem_write(i_mem_write),
        .i_mem_unsigned(i_mem_unsigned),

        .i_result_src(i_result_src),
        .i_mem_size(i_mem_size),

        .o_alu_result(o_alu_result),
        .o_auipc_result(o_auipc_result),
        .o_store_data(o_store_data),
        .o_pc_plus4(o_pc_plus4),

        .o_rd(o_rd),

        .o_valid(o_valid),
        .o_reg_write(o_reg_write),
        .o_mem_read(o_mem_read),
        .o_mem_write(o_mem_write),
        .o_mem_unsigned(o_mem_unsigned),

        .o_result_src(o_result_src),
        .o_mem_size(o_mem_size)
    );

endmodule