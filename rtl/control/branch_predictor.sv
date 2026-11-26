module branch_predictor (
    input  logic        i_clk,
    input  logic        i_rst_n,

    input  logic [31:0] i_fetch_pc,
    input  logic [31:0] i_update_pc,

    input  logic        i_update_valid,
    input  logic        i_actual_taken,

    output logic        o_predict_taken
);

    // Branch History Table
    logic [1:0] bht [0:63];

    logic [5:0] fetch_index;
    logic [5:0] update_index;

    // Seleccion de entradas
    assign fetch_index  = i_fetch_pc[7:2];
    assign update_index = i_update_pc[7:2];

    // Prediccion combinacional
    assign o_predict_taken = bht[fetch_index][1];

    // Actualizacion de contadores
    always_ff @(posedge i_clk or negedge i_rst_n) begin

        if (!i_rst_n) begin

            // Inicializar en Weakly Not Taken
            for (int i = 0; i < 64; i++) begin
                bht[i] <= 2'b01;
            end

        end

        else if (i_update_valid) begin

            if (i_actual_taken) begin

                // Incremento saturado
                if (bht[update_index] != 2'b11)
                    bht[update_index] <=
                        bht[update_index] + 2'd1;

            end

            else begin

                // Decremento saturado
                if (bht[update_index] != 2'b00)
                    bht[update_index] <=
                        bht[update_index] - 2'd1;

            end

        end

    end

endmodule