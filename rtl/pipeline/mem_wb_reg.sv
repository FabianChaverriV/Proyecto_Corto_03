module mem_wb_reg (
    input logic i_clk,
    input logic i_rst_n,
    input logic i_en,
    input logic i_flush,

    // Entradas de datos
    input logic [31:0] i_alu_result,
    input logic [31:0] i_auipc_result,
    input logic [31:0] i_load_data,
    input logic [31:0] i_pc_plus4,

    input logic [4:0] i_rd,

    // Entradas de control
    input logic i_valid,
    input logic i_reg_write,
    input logic [1:0] i_result_src,

    // Salidas de datos
    output logic [31:0] o_alu_result,
    output logic [31:0] o_auipc_result,
    output logic [31:0] o_load_data,
    output logic [31:0] o_pc_plus4,

    output logic [4:0] o_rd,

    // Salidas de control
    output logic o_valid,
    output logic o_reg_write,
    output logic [1:0] o_result_src
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin

        // Reset o Flush
        if (!i_rst_n || i_flush) begin

            o_alu_result   <= 0;
            o_auipc_result <= 0;
            o_load_data    <= 0;
            o_pc_plus4     <= 0;

            o_rd           <= 0;

            o_valid        <= 0;
            o_reg_write    <= 0;
            o_result_src   <= 0;

        end

        // Capturar informacion
        else if (i_en) begin

            o_alu_result   <= i_alu_result;
            o_auipc_result <= i_auipc_result;
            o_load_data    <= i_load_data;
            o_pc_plus4     <= i_pc_plus4;

            o_rd           <= i_rd;

            o_valid        <= i_valid;
            o_reg_write    <= i_reg_write;
            o_result_src   <= i_result_src;

        end

    end

endmodule