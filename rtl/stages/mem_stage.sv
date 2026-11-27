module mem_stage (
    input logic i_clk,
    input logic i_rst_n,

    // Entradas EX/MEM
    input logic [31:0] i_alu_result,
    input logic [31:0] i_auipc_result,
    input logic [31:0] i_store_data,
    input logic [31:0] i_pc_plus4,

    input logic [4:0] i_rd,

    input logic i_valid,
    input logic i_reg_write,
    input logic i_mem_read,
    input logic i_mem_write,
    input logic i_mem_unsigned,

    input logic [1:0] i_result_src,
    input logic [1:0] i_mem_size,

    // Salidas MEM/WB
    output logic [31:0] o_alu_result,
    output logic [31:0] o_auipc_result,
    output logic [31:0] o_load_data,
    output logic [31:0] o_pc_plus4,

    output logic [4:0] o_rd,

    output logic o_valid,
    output logic o_reg_write,
    output logic [1:0] o_result_src,

    // Forwarding hacia EX
    output logic [31:0] o_ex_forward_data
);

    // Senales internas
    logic [31:0] load_data;
    logic [31:0] forward_data;

    logic access_ok;
    logic memory_valid;

    // Validar instruccion y acceso
    assign memory_valid =
        i_rst_n && i_valid && access_ok;

    // Memoria de datos
    data_memory dmem (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_valid(i_valid),
        .i_read(i_mem_read),
        .i_write(i_mem_write),
        .i_unsigned(i_mem_unsigned),

        .i_size(i_mem_size),
        .i_addr(i_alu_result),
        .i_wdata(i_store_data),

        .o_rdata(load_data),
        .o_access_ok(access_ok)
    );

    // Seleccionar resultado para forwarding
    mux4 #(
        .WIDTH(32)
    ) forward_mux (
        .i_d0(i_alu_result),
        .i_d1(32'd0),
        .i_d2(i_pc_plus4),
        .i_d3(i_auipc_result),

        .i_sel(i_result_src),
        .o_y(forward_data)
    );

    // Solo adelantar resultados disponibles
    assign o_ex_forward_data =
        (memory_valid &&
         i_reg_write &&
         !i_mem_read &&
         (i_rd != 5'd0))
        ? forward_data
        : 32'd0;

    // Registro de segmentacion MEM/WB
    mem_wb_reg mem_wb (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_en(1'b1),
        .i_flush(!memory_valid),

        .i_alu_result(i_alu_result),
        .i_auipc_result(i_auipc_result),
        .i_load_data(load_data),
        .i_pc_plus4(i_pc_plus4),

        .i_rd(i_rd),

        .i_valid(memory_valid),
        .i_reg_write(i_reg_write),
        .i_result_src(i_result_src),

        .o_alu_result(o_alu_result),
        .o_auipc_result(o_auipc_result),
        .o_load_data(o_load_data),
        .o_pc_plus4(o_pc_plus4),

        .o_rd(o_rd),

        .o_valid(o_valid),
        .o_reg_write(o_reg_write),
        .o_result_src(o_result_src)
    );

endmodule