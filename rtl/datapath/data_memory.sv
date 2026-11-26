module data_memory (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_valid,
    input  logic        i_read,
    input  logic        i_write,
    input  logic        i_unsigned,
    input  logic [1:0]  i_size,
    input  logic [31:0] i_addr,
    input  logic [31:0] i_wdata,
    output logic [31:0] o_rdata,
    output logic        o_access_ok
);

    // Memoria de 4096 bytes
    logic [7:0] memory [0:4095];

    // Validacion del acceso
    always_comb begin

        o_access_ok = 1'b1;

        if (i_valid && (i_read || i_write)) begin

            o_access_ok = 1'b0;

            if (i_rst_n &&
                (i_read ^ i_write) &&
                (i_addr < 32'd4096)) begin

                case (i_size)

                    // Byte
                    2'b00: o_access_ok = 1'b1;

                    // Halfword
                    2'b01: begin
                        o_access_ok =
                            (i_addr[0] == 1'b0) &&
                            (i_addr <= 32'd4094);
                    end

                    // Word
                    2'b10: begin
                        o_access_ok =
                            (i_addr[1:0] == 2'b00) &&
                            (i_addr <= 32'd4092);
                    end

                    default: o_access_ok = 1'b0;

                endcase

            end

        end

    end

    // Escritura sincrona Little Endian
    always_ff @(posedge i_clk) begin

        if (i_rst_n && i_valid &&
            i_write && o_access_ok) begin

            case (i_size)

                // SB
                2'b00: begin

                    memory[i_addr] <= i_wdata[7:0];

                end

                // SH
                2'b01: begin

                    memory[i_addr]     <= i_wdata[7:0];
                    memory[i_addr + 1] <= i_wdata[15:8];

                end

                // SW
                2'b10: begin

                    memory[i_addr]     <= i_wdata[7:0];
                    memory[i_addr + 1] <= i_wdata[15:8];
                    memory[i_addr + 2] <= i_wdata[23:16];
                    memory[i_addr + 3] <= i_wdata[31:24];

                end

                default: begin
                end

            endcase

        end

    end

    // Lectura asincrona
    always_comb begin

        o_rdata = 32'd0;

        if (i_rst_n && i_valid &&
            i_read && o_access_ok) begin

            case (i_size)

                // LB y LBU
                2'b00: begin

                    if (i_unsigned)
                        o_rdata = {
                            24'd0,
                            memory[i_addr]
                        };

                    else
                        o_rdata = {
                            {24{memory[i_addr][7]}},
                            memory[i_addr]
                        };

                end

                // LH y LHU
                2'b01: begin

                    if (i_unsigned)
                        o_rdata = {
                            16'd0,
                            memory[i_addr + 1],
                            memory[i_addr]
                        };

                    else
                        o_rdata = {
                            {16{memory[i_addr + 1][7]}},
                            memory[i_addr + 1],
                            memory[i_addr]
                        };

                end

                // LW
                2'b10: begin

                    o_rdata = {
                        memory[i_addr + 3],
                        memory[i_addr + 2],
                        memory[i_addr + 1],
                        memory[i_addr]
                    };

                end

                default: o_rdata = 32'd0;

            endcase

        end

    end

endmodule