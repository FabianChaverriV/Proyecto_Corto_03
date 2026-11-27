module if_id_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,
    input  logic        i_flush,

    input  logic [31:0] i_instr,
    input  logic [31:0] i_pc,
    input  logic [31:0] i_pc_plus4,
    input  logic [31:0] i_predicted_pc,
    input  logic        i_predicted_taken,
    input  logic        i_valid,

    output logic [31:0] o_instr,
    output logic [31:0] o_pc,
    output logic [31:0] o_pc_plus4,
    output logic [31:0] o_predicted_pc,
    output logic        o_predicted_taken,
    output logic        o_valid
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin

        // Prioridad 1: Reset asincrono
        if (!i_rst_n) begin

            o_instr           <= 32'd0;
            o_pc              <= 32'd0;
            o_pc_plus4        <= 32'd0;
            o_predicted_pc    <= 32'd0;
            o_predicted_taken <= 1'b0;
            o_valid           <= 1'b0;

        end

        // Prioridad 2: Flush
        else if (i_flush) begin

            o_instr           <= 32'd0;
            o_pc              <= 32'd0;
            o_pc_plus4        <= 32'd0;
            o_predicted_pc    <= 32'd0;
            o_predicted_taken <= 1'b0;
            o_valid           <= 1'b0;

        end

        // Prioridad 3: Capturar informacion
        else if (i_en) begin

            o_instr           <= i_instr;
            o_pc              <= i_pc;
            o_pc_plus4        <= i_pc_plus4;
            o_predicted_pc    <= i_predicted_pc;
            o_predicted_taken <= i_predicted_taken;
            o_valid           <= i_valid;

        end

        // Si i_en = 0, conservar informacion

    end

endmodule