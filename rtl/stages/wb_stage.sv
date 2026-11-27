module wb_stage (
    input logic i_rst_n,

    // Entradas MEM/WB
    input logic [31:0] i_alu_result,
    input logic [31:0] i_auipc_result,
    input logic [31:0] i_load_data,
    input logic [31:0] i_pc_plus4,

    input logic [4:0] i_rd,

    input logic i_valid,
    input logic i_reg_write,
    input logic [1:0] i_result_src,

    // Salidas hacia Register File y Forwarding
    output logic o_wb_we,
    output logic [4:0] o_wb_rd,
    output logic [31:0] o_wb_data
);

    // Seleccionar resultado final
    mux4 #(
        .WIDTH(32)
    ) result_mux (
        .i_d0(i_alu_result),
        .i_d1(i_load_data),
        .i_d2(i_pc_plus4),
        .i_d3(i_auipc_result),

        .i_sel(i_result_src),
        .o_y(o_wb_data)
    );

    // Registro destino
    assign o_wb_rd = i_rd;

    // Habilitar escritura
    assign o_wb_we =
        i_rst_n &&
        i_valid &&
        i_reg_write &&
        (i_rd != 5'd0);

endmodule