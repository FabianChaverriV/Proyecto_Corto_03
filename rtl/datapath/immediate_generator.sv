module immediate_generator (
    input  logic [31:0] i_instr,
    output logic [31:0] o_imm
);

    always_comb begin

        case (i_instr[6:0])

            // Formato I: ALU, LOAD y JALR
            7'b0010011,
            7'b0000011,
            7'b1100111: begin

                o_imm = {
                    {20{i_instr[31]}},
                    i_instr[31:20]
                };

            end

            // Formato S: STORE
            7'b0100011: begin

                o_imm = {
                    {20{i_instr[31]}},
                    i_instr[31:25],
                    i_instr[11:7]
                };

            end

            // Formato B: BRANCH
            7'b1100011: begin

                o_imm = {
                    {19{i_instr[31]}},
                    i_instr[31],
                    i_instr[7],
                    i_instr[30:25],
                    i_instr[11:8],
                    1'b0
                };

            end

            // Formato U: LUI y AUIPC
            7'b0110111,
            7'b0010111: begin

                o_imm = {
                    i_instr[31:12],
                    12'b0
                };

            end

            // Formato J: JAL
            7'b1101111: begin

                o_imm = {
                    {11{i_instr[31]}},
                    i_instr[31],
                    i_instr[19:12],
                    i_instr[20],
                    i_instr[30:21],
                    1'b0
                };

            end

            // Formato R u opcode no soportado
            default: o_imm = 32'd0;

        endcase

    end

endmodule