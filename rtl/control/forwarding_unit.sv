module forwarding_unit (
    input  logic [4:0] i_rs1,
    input  logic [4:0] i_rs2,
    input  logic [4:0] i_ex_rd,
    input  logic [4:0] i_wb_rd,

    input  logic       i_valid,
    input  logic       i_uses_rs1,
    input  logic       i_uses_rs2,

    input  logic       i_ex_valid,
    input  logic       i_ex_reg_write,
    input  logic       i_ex_mem_read,

    input  logic       i_wb_valid,
    input  logic       i_wb_reg_write,

    output logic [1:0] o_forward_a,
    output logic [1:0] o_forward_b
);

    always_comb begin

        // Valores predeterminados
        o_forward_a = 2'b00;
        o_forward_b = 2'b00;

        // Forwarding del operando A
        if (i_valid && i_uses_rs1) begin

            // Prioridad 1: EX/MEM
            if (i_ex_valid &&
                i_ex_reg_write &&
                (i_ex_rd != 5'd0) &&
                (i_ex_rd == i_rs1)) begin

                if (!i_ex_mem_read)
                    o_forward_a = 2'b10;

            end

            // Prioridad 2: MEM/WB
            else if (i_wb_valid &&
                     i_wb_reg_write &&
                     (i_wb_rd != 5'd0) &&
                     (i_wb_rd == i_rs1)) begin

                o_forward_a = 2'b01;

            end

        end

        // Forwarding del operando B
        if (i_valid && i_uses_rs2) begin

            // Prioridad 1: EX/MEM
            if (i_ex_valid &&
                i_ex_reg_write &&
                (i_ex_rd != 5'd0) &&
                (i_ex_rd == i_rs2)) begin

                if (!i_ex_mem_read)
                    o_forward_b = 2'b10;

            end

            // Prioridad 2: MEM/WB
            else if (i_wb_valid &&
                     i_wb_reg_write &&
                     (i_wb_rd != 5'd0) &&
                     (i_wb_rd == i_rs2)) begin

                o_forward_b = 2'b01;

            end

        end

    end

endmodule