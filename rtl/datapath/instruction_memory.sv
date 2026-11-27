module instruction_memory (
    input  logic [31:0] i_addr,
    output logic [31:0] o_instr,
    output logic        o_valid
);

    // Memoria de 1024 palabras de 32 bits
    logic [31:0] memory [0:1023];

    // Validar rango y alineamiento
    assign o_valid =
        (i_addr[31:12] == 20'd0) &&
        (i_addr[1:0] == 2'b00);

    // Lectura asincrona
    always_comb begin

        if (o_valid) begin

            o_instr = memory[i_addr[11:2]];

        end else begin

            // NOP para direcciones invalidas
            o_instr = 32'h00000013;

        end

    end

endmodule