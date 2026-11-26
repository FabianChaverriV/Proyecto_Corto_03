module mux4 #(
    parameter WIDTH = 32
)(
    input  logic [WIDTH-1:0] i_d0,
    input  logic [WIDTH-1:0] i_d1,
    input  logic [WIDTH-1:0] i_d2,
    input  logic [WIDTH-1:0] i_d3,
    input  logic [1:0]       i_sel,
    output logic [WIDTH-1:0] o_y
);

    always_comb begin

        case (i_sel)

            2'b00: o_y = i_d0;
            2'b01: o_y = i_d1;
            2'b10: o_y = i_d2;
            2'b11: o_y = i_d3;

            default: o_y = '0;

        endcase

    end

endmodule