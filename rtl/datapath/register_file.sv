module register_file (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_we,
    input  logic [4:0]  i_rs1,
    input  logic [4:0]  i_rs2,
    input  logic [4:0]  i_rd,
    input  logic [31:0] i_wdata,
    output logic [31:0] o_rdata1,
    output logic [31:0] o_rdata2
);

    // Banco de 32 registros de 32 bits
    logic [31:0] registers [0:31];

    // Escritura sincrona y reset asincrono
    always_ff @(posedge i_clk or negedge i_rst_n) begin

        if (!i_rst_n) begin

            for (int i = 0; i < 32; i++) begin
                registers[i] <= 32'd0;
            end

        end else if (i_we && (i_rd != 5'd0)) begin

            registers[i_rd] <= i_wdata;

        end

    end

    // Puerto de lectura 1
    always_comb begin

        if (!i_rst_n || (i_rs1 == 5'd0))
            o_rdata1 = 32'd0;

        else if (i_we && (i_rd == i_rs1))
            o_rdata1 = i_wdata;

        else
            o_rdata1 = registers[i_rs1];

    end

    // Puerto de lectura 2
    always_comb begin

        if (!i_rst_n || (i_rs2 == 5'd0))
            o_rdata2 = 32'd0;

        else if (i_we && (i_rd == i_rs2))
            o_rdata2 = i_wdata;

        else
            o_rdata2 = registers[i_rs2];

    end

endmodule