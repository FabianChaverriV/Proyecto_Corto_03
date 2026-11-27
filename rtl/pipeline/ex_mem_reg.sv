module ex_mem_reg (
    input logic i_clk,
    input logic i_rst_n,
    input logic i_en,
    input logic i_flush,

    // Entradas de datos
    input logic [31:0] i_alu_result,
    input logic [31:0] i_auipc_result,
    input logic [31:0] i_store_data,
    input logic [31:0] i_pc_plus4,

    input logic [4:0] i_rd,

    // Entradas de control
    input logic i_valid,
    input logic i_reg_write,
    input logic i_mem_read,
    input logic i_mem_write,
    input logic i_mem_unsigned,

    input logic [1:0] i_result_src,
    input logic [1:0] i_mem_size,

    // Salidas de datos
    output logic [31:0] o_alu_result,
    output logic [31:0] o_auipc_result,
    output logic [31:0] o_store_data,
    output logic [31:0] o_pc_plus4,

    output logic [4:0] o_rd,

    // Salidas de control
    output logic o_valid,
    output logic o_reg_write,
    output logic o_mem_read,
    output logic o_mem_write,
    output logic o_mem_unsigned,

    output logic [1:0] o_result_src,
    output logic [1:0] o_mem_size
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin

        // Reset o Flush
        if (!i_rst_n || i_flush) begin

            o_alu_result   <= 0;
            o_auipc_result <= 0;
            o_store_data   <= 0;
            o_pc_plus4     <= 0;

            o_rd           <= 0;

            o_valid        <= 0;
            o_reg_write    <= 0;
            o_mem_read     <= 0;
            o_mem_write    <= 0;
            o_mem_unsigned <= 0;

            o_result_src   <= 0;
            o_mem_size     <= 0;

        end

        // Capturar informacion
        else if (i_en) begin

            o_alu_result   <= i_alu_result;
            o_auipc_result <= i_auipc_result;
            o_store_data   <= i_store_data;
            o_pc_plus4     <= i_pc_plus4;

            o_rd           <= i_rd;

            o_valid        <= i_valid;
            o_reg_write    <= i_reg_write;
            o_mem_read     <= i_mem_read;
            o_mem_write    <= i_mem_write;
            o_mem_unsigned <= i_mem_unsigned;

            o_result_src   <= i_result_src;
            o_mem_size     <= i_mem_size;

        end

    end

endmodule