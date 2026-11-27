`timescale 1ns/1ps

module tb_wb_stage;

    logic i_rst_n;

    logic [31:0] i_alu_result;
    logic [31:0] i_auipc_result;
    logic [31:0] i_load_data;
    logic [31:0] i_pc_plus4;

    logic [4:0] i_rd;

    logic i_valid;
    logic i_reg_write;
    logic [1:0] i_result_src;

    wire o_wb_we;
    wire [4:0] o_wb_rd;
    wire [31:0] o_wb_data;

    integer tests = 0;

    wb_stage dut (.*);

    // Verificacion automatica
    task check(
        input logic condition,
        input string description
    );

        if (condition !== 1'b1)
            $fatal(1, "FAIL: %s", description);

        tests = tests + 1;

        $display(
            "PASS: test=%0d %s",
            tests,
            description
        );

    endtask

    initial begin

        $dumpfile("results/wb_stage.vcd");
        $dumpvars(0, tb_wb_stage);

        // Configuracion inicial
        i_rst_n = 1;

        i_alu_result = 30;
        i_load_data = 50;
        i_pc_plus4 = 104;
        i_auipc_result = 32'h00001100;

        i_rd = 5;

        i_valid = 1;
        i_reg_write = 1;

        // 1. Resultado ALU
        i_result_src = 2'b00;

        #1;

        check(
            o_wb_data == 30 &&
            o_wb_rd == 5 &&
            o_wb_we,
            "Seleccion ALU"
        );

        // 2. Resultado Load
        i_result_src = 2'b01;

        #1;

        check(
            o_wb_data == 50 &&
            o_wb_we,
            "Seleccion Load Data"
        );

        // 3. Resultado JAL/JALR
        i_result_src = 2'b10;

        #1;

        check(
            o_wb_data == 104 &&
            o_wb_we,
            "Seleccion PC mas 4"
        );

        // 4. Resultado AUIPC
        i_result_src = 2'b11;

        #1;

        check(
            o_wb_data == 32'h00001100 &&
            o_wb_we,
            "Seleccion AUIPC"
        );

        // 5. Cambio combinacional de datos
        i_result_src = 2'b00;
        i_alu_result = 32'hDEADBEEF;

        #1;

        check(
            o_wb_data == 32'hDEADBEEF,
            "Cambio combinacional ALU"
        );

        // 6. Resultado negativo
        i_result_src = 2'b01;
        i_load_data = 32'hFFFFFF80;

        #1;

        check(
            o_wb_data == 32'hFFFFFF80,
            "Load negativo conserva bits"
        );

        // 7. Instruccion invalida
        i_valid = 0;

        #1;

        check(
            !o_wb_we,
            "Instruccion invalida"
        );

        // 8. RegWrite deshabilitado
        i_valid = 1;
        i_reg_write = 0;

        #1;

        check(
            !o_wb_we,
            "RegWrite deshabilitado"
        );

        // 9. Registro x0
        i_reg_write = 1;
        i_rd = 0;

        #1;

        check(
            !o_wb_we &&
            o_wb_rd == 0,
            "Proteccion registro x0"
        );

        // 10. Reset activo
        i_rd = 5;
        i_rst_n = 0;

        #1;

        check(
            !o_wb_we,
            "Reset bloquea escritura"
        );

        // 11. Recuperacion
        i_rst_n = 1;

        #1;

        check(
            o_wb_we,
            "Recuperacion despues del reset"
        );

        // 12 a 43.
        // Verificar los 32 registros destino
        for (int r = 0; r < 32; r++) begin

            i_rd = r[4:0];

            #1;

            check(
                (o_wb_rd == r[4:0]) &&
                (o_wb_we == (r != 0)),
                $sformatf(
                    "Registro destino x%0d",
                    r
                )
            );

        end

        // 44 a 51.
        // Todas las combinaciones de control
        i_rd = 5;

        for (int c = 0; c < 8; c++) begin

            i_rst_n = c[2];
            i_valid = c[1];
            i_reg_write = c[0];

            #1;

            check(
                o_wb_we == (c == 7),
                $sformatf(
                    "Control rst=%b valid=%b reg_write=%b",
                    i_rst_n,
                    i_valid,
                    i_reg_write
                )
            );

        end

        // 52 a 55.
        // Verificar x0 con todas las fuentes
        i_rst_n = 1;
        i_valid = 1;
        i_reg_write = 1;
        i_rd = 0;

        for (int s = 0; s < 4; s++) begin

            i_result_src = s[1:0];

            #1;

            check(
                !o_wb_we,
                $sformatf(
                    "Proteccion x0 ResultSrc=%b",
                    i_result_src
                )
            );

        end

        // 56. Resultado disponible para forwarding
        i_rd = 7;
        i_result_src = 2'b00;
        i_alu_result = 1234;

        #1;

        check(
            o_wb_we &&
            o_wb_rd == 7 &&
            o_wb_data == 1234,
            "Resultado final para forwarding"
        );

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL WB STAGE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
    