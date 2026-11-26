module hazard_detection_unit (
    input  logic       i_id_valid,
    input  logic       i_id_uses_rs1,
    input  logic       i_id_uses_rs2,

    input  logic [4:0] i_id_rs1,
    input  logic [4:0] i_id_rs2,

    input  logic       i_ex_valid,
    input  logic       i_ex_mem_read,
    input  logic [4:0] i_ex_rd,

    input  logic       i_mispredict,

    output logic       o_stall_pc,
    output logic       o_stall_if_id,
    output logic       o_flush_if_id,
    output logic       o_flush_id_ex,
    output logic       o_redirect_pc
);

    logic load_use_hazard;

    // Detectar dependencia Load-Use
    assign load_use_hazard =
        i_id_valid &&
        i_ex_valid &&
        i_ex_mem_read &&
        (i_ex_rd != 5'd0) &&
        (
            (i_id_uses_rs1 && (i_id_rs1 == i_ex_rd)) ||
            (i_id_uses_rs2 && (i_id_rs2 == i_ex_rd))
        );

    always_comb begin

        // Funcionamiento normal
        o_stall_pc    = 0;
        o_stall_if_id = 0;
        o_flush_if_id = 0;
        o_flush_id_ex = 0;
        o_redirect_pc = 0;

        // Prioridad 1: prediccion incorrecta
        if (i_mispredict) begin

            o_flush_if_id = 1;
            o_flush_id_ex = 1;
            o_redirect_pc = 1;

        end

        // Prioridad 2: dependencia Load-Use
        else if (load_use_hazard) begin

            o_stall_pc    = 1;
            o_stall_if_id = 1;
            o_flush_id_ex = 1;

        end

    end

endmodule