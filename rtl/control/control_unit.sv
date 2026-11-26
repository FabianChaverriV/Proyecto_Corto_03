module control_unit (
    input  logic [31:0] i_instr,

    output logic       o_legal,
    output logic       o_uses_rs1,
    output logic       o_uses_rs2,
    output logic       o_reg_write,
    output logic       o_mem_read,
    output logic       o_mem_write,
    output logic       o_mem_unsigned,
    output logic       o_alu_src_imm,
    output logic       o_branch,

    output logic [3:0] o_alu_op,
    output logic [1:0] o_result_src,
    output logic [1:0] o_mem_size,
    output logic [1:0] o_jump
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = i_instr[6:0];
    assign funct3 = i_instr[14:12];
    assign funct7 = i_instr[31:25];

    always_comb begin

        // Valores predeterminados
        o_legal        = 0;
        o_uses_rs1     = 0;
        o_uses_rs2     = 0;
        o_reg_write    = 0;
        o_mem_read     = 0;
        o_mem_write    = 0;
        o_mem_unsigned = 0;
        o_alu_src_imm  = 0;
        o_branch       = 0;
        o_alu_op       = 4'd0;
        o_result_src   = 2'b00;
        o_mem_size     = 2'b10;
        o_jump         = 2'b00;

        case (opcode)

            // FORMATO R
            7'b0110011: begin

                o_uses_rs1  = 1;
                o_uses_rs2  = 1;
                o_reg_write = 1;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            o_legal  = 1;
                            o_alu_op = 4'd0; // ADD
                        end
                        else if (funct7 == 7'b0100000) begin
                            o_legal  = 1;
                            o_alu_op = 4'd1; // SUB
                        end
                    end

                    3'b001: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd2; // SLL
                    end

                    3'b010: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd3; // SLT
                    end

                    3'b011: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd4; // SLTU
                    end

                    3'b100: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd5; // XOR
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            o_legal  = 1;
                            o_alu_op = 4'd6; // SRL
                        end
                        else if (funct7 == 7'b0100000) begin
                            o_legal  = 1;
                            o_alu_op = 4'd7; // SRA
                        end
                    end

                    3'b110: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd8; // OR
                    end

                    3'b111: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd9; // AND
                    end

                    default: o_legal = 0;

                endcase

            end

            // FORMATO I: operaciones aritmeticas
            7'b0010011: begin

                o_uses_rs1    = 1;
                o_reg_write   = 1;
                o_alu_src_imm = 1;
                o_legal       = 1;

                case (funct3)

                    3'b000: o_alu_op = 4'd0; // ADDI
                    3'b010: o_alu_op = 4'd3; // SLTI
                    3'b011: o_alu_op = 4'd4; // SLTIU
                    3'b100: o_alu_op = 4'd5; // XORI
                    3'b110: o_alu_op = 4'd8; // ORI
                    3'b111: o_alu_op = 4'd9; // ANDI

                    3'b001: begin
                        o_legal  = (funct7 == 7'b0000000);
                        o_alu_op = 4'd2; // SLLI
                    end

                    3'b101: begin

                        if (funct7 == 7'b0000000)
                            o_alu_op = 4'd6; // SRLI

                        else if (funct7 == 7'b0100000)
                            o_alu_op = 4'd7; // SRAI

                        else
                            o_legal = 0;

                    end

                    default: o_legal = 0;

                endcase

            end

            // LOAD
            7'b0000011: begin

                o_uses_rs1    = 1;
                o_reg_write   = 1;
                o_mem_read    = 1;
                o_alu_src_imm = 1;
                o_result_src  = 2'b01;
                o_alu_op      = 4'd0;
                o_legal       = 1;

                case (funct3)

                    // LB
                    3'b000: o_mem_size = 2'b00;

                    // LH
                    3'b001: o_mem_size = 2'b01;

                    // LW
                    3'b010: o_mem_size = 2'b10;

                    // LBU
                    3'b100: begin
                        o_mem_size     = 2'b00;
                        o_mem_unsigned = 1;
                    end

                    // LHU
                    3'b101: begin
                        o_mem_size     = 2'b01;
                        o_mem_unsigned = 1;
                    end

                    default: o_legal = 0;

                endcase

            end

            // STORE
            7'b0100011: begin

                o_uses_rs1    = 1;
                o_uses_rs2    = 1;
                o_mem_write   = 1;
                o_alu_src_imm = 1;
                o_alu_op      = 4'd0;
                o_legal       = 1;

                case (funct3)

                    3'b000: o_mem_size = 2'b00; // SB
                    3'b001: o_mem_size = 2'b01; // SH
                    3'b010: o_mem_size = 2'b10; // SW

                    default: o_legal = 0;

                endcase

            end

            // BRANCH
            7'b1100011: begin

                o_uses_rs1 = 1;
                o_uses_rs2 = 1;
                o_branch   = 1;

                case (funct3)

                    3'b000, // BEQ
                    3'b001, // BNE
                    3'b100, // BLT
                    3'b101, // BGE
                    3'b110, // BLTU
                    3'b111: // BGEU
                        o_legal = 1;

                    default: o_legal = 0;

                endcase

            end

            // LUI
            7'b0110111: begin

                o_legal       = 1;
                o_reg_write   = 1;
                o_alu_src_imm = 1;
                o_alu_op      = 4'd10;
                o_result_src  = 2'b00;

            end

            // AUIPC
            7'b0010111: begin

                o_legal       = 1;
                o_reg_write   = 1;
                o_alu_src_imm = 1;
                o_result_src  = 2'b11;

            end

            // JAL
            7'b1101111: begin

                o_legal      = 1;
                o_reg_write  = 1;
                o_result_src = 2'b10;
                o_jump       = 2'b01;

            end

            // JALR
            7'b1100111: begin

                o_legal       = (funct3 == 3'b000);
                o_uses_rs1    = 1;
                o_reg_write   = 1;
                o_alu_src_imm = 1;
                o_result_src  = 2'b10;
                o_jump        = 2'b10;

            end

            default: o_legal = 0;

        endcase

        // Bloquear efectos de instrucciones ilegales
        if (!o_legal) begin

            o_uses_rs1     = 0;
            o_uses_rs2     = 0;
            o_reg_write    = 0;
            o_mem_read     = 0;
            o_mem_write    = 0;
            o_mem_unsigned = 0;
            o_alu_src_imm  = 0;
            o_branch       = 0;
            o_alu_op       = 4'd0;
            o_result_src   = 2'b00;
            o_mem_size     = 2'b10;
            o_jump         = 2'b00;

        end

    end

endmodule