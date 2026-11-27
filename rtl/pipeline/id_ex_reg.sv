module id_ex_reg (
    input logic i_clk,
    input logic i_rst_n,
    input logic i_en,
    input logic i_flush,

    // Entradas de datos
    input logic [31:0] i_pc,
    input logic [31:0] i_pc_plus4,
    input logic [31:0] i_predicted_pc,
    input logic [31:0] i_rs1_data,
    input logic [31:0] i_rs2_data,
    input logic [31:0] i_imm,

    input logic [4:0] i_rs1,
    input logic [4:0] i_rs2,
    input logic [4:0] i_rd,

    // Entradas de control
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

    // Salidas de datos
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_predicted_pc,
    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data,
    output logic [31:0] o_imm,

    output logic [4:0] o_rs1,
    output logic [4:0] o_rs2,
    output logic [4:0] o_rd,

    // Salidas de control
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

    always_ff @(posedge i_clk or negedge i_rst_n) begin

        // Reset o Flush
        if (!i_rst_n || i_flush) begin

            o_pc              <= 0;
            o_pc_plus4        <= 0;
            o_predicted_pc    <= 0;
            o_rs1_data        <= 0;
            o_rs2_data        <= 0;
            o_imm             <= 0;

            o_rs1             <= 0;
            o_rs2             <= 0;
            o_rd              <= 0;

            o_valid           <= 0;
            o_predicted_taken <= 0;
            o_uses_rs1        <= 0;
            o_uses_rs2        <= 0;
            o_reg_write       <= 0;
            o_mem_read        <= 0;
            o_mem_write       <= 0;
            o_mem_unsigned    <= 0;
            o_alu_src_imm     <= 0;
            o_branch          <= 0;

            o_alu_op          <= 0;
            o_funct3          <= 0;
            o_result_src      <= 0;
            o_mem_size        <= 0;
            o_jump            <= 0;

        end

        // Capturar informacion
        else if (i_en) begin

            o_pc              <= i_pc;
            o_pc_plus4        <= i_pc_plus4;
            o_predicted_pc    <= i_predicted_pc;
            o_rs1_data        <= i_rs1_data;
            o_rs2_data        <= i_rs2_data;
            o_imm             <= i_imm;

            o_rs1             <= i_rs1;
            o_rs2             <= i_rs2;
            o_rd              <= i_rd;

            o_valid           <= i_valid;
            o_predicted_taken <= i_predicted_taken;
            o_uses_rs1        <= i_uses_rs1;
            o_uses_rs2        <= i_uses_rs2;
            o_reg_write       <= i_reg_write;
            o_mem_read        <= i_mem_read;
            o_mem_write       <= i_mem_write;
            o_mem_unsigned    <= i_mem_unsigned;
            o_alu_src_imm     <= i_alu_src_imm;
            o_branch          <= i_branch;

            o_alu_op          <= i_alu_op;
            o_funct3          <= i_funct3;
            o_result_src      <= i_result_src;
            o_mem_size        <= i_mem_size;
            o_jump            <= i_jump;

        end

    end

endmodule