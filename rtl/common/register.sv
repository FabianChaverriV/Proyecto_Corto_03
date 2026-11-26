module register #(
    parameter WIDTH = 32
)(
    input  logic             i_clk,
    input  logic             i_rst_n,
    input  logic             i_en,
    input  logic             i_clear,
    input  logic [WIDTH-1:0] i_d,
    output logic [WIDTH-1:0] o_q
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin

        if (!i_rst_n)
            o_q <= '0;

        else if (i_clear)
            o_q <= '0;

        else if (i_en)
            o_q <= i_d;

    end

endmodule