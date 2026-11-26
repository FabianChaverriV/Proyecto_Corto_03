module branch_comparator (
    input  logic [31:0] i_a,
    input  logic [31:0] i_b,
    input  logic [2:0]  i_funct3,
    output logic        o_taken
);

    always_comb begin

        case (i_funct3)

            // BEQ
            3'b000: o_taken = (i_a == i_b);

            // BNE
            3'b001: o_taken = (i_a != i_b);

            // BLT
            3'b100: o_taken = ($signed(i_a) < $signed(i_b));

            // BGE
            3'b101: o_taken = ($signed(i_a) >= $signed(i_b));

            // BLTU
            3'b110: o_taken = (i_a < i_b);

            // BGEU
            3'b111: o_taken = (i_a >= i_b);

            // Comparacion no soportada
            default: o_taken = 1'b0;

        endcase

    end

endmodule