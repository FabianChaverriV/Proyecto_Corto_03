module alu (
    input  logic [31:0] i_a,
    input  logic [31:0] i_b,
    input  logic [3:0]  i_alu_op,
    output logic [31:0] o_result
);

    always_comb begin

        case (i_alu_op)

            // ADD
            4'd0: o_result = i_a + i_b;

            // SUB
            4'd1: o_result = i_a - i_b;

            // SLL
            4'd2: o_result = i_a << i_b[4:0];

            // SLT
            4'd3: o_result =
                ($signed(i_a) < $signed(i_b))
                ? 32'd1 : 32'd0;

            // SLTU
            4'd4: o_result =
                (i_a < i_b) ? 32'd1 : 32'd0;

            // XOR
            4'd5: o_result = i_a ^ i_b;

            // SRL
            4'd6: o_result = i_a >> i_b[4:0];

            // SRA
            4'd7: o_result =
                $signed(i_a) >>> i_b[4:0];

            // OR
            4'd8: o_result = i_a | i_b;

            // AND
            4'd9: o_result = i_a & i_b;

            // PASS_B
            4'd10: o_result = i_b;

            // Operacion no soportada
            default: o_result = 32'd0;

        endcase

    end

endmodule