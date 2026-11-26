`timescale 1ns/1ps

module tb_register_file;

    logic i_clk;
    logic i_rst_n;
    logic i_we;

    logic [4:0] i_rs1;
    logic [4:0] i_rs2;
    logic [4:0] i_rd;

    logic [31:0] i_wdata;
    logic [31:0] o_rdata1;
    logic [31:0] o_rdata2;

    register_file dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_we(i_we),
        .i_rs1(i_rs1),
        .i_rs2(i_rs2),
        .i_rd(i_rd),
        .i_wdata(i_wdata),
        .o_rdata1(o_rdata1),
        .o_rdata2(o_rdata2)
    );

    // Generacion del reloj
    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificacion automatica
    task check(
        input logic [31:0] expected1,
        input logic [31:0] expected2
    );

        if (o_rdata1 !== expected1 ||
            o_rdata2 !== expected2)

            $fatal(1,
                "FAIL: esperado=%h,%h obtenido=%h,%h",
                expected1, expected2,
                o_rdata1, o_rdata2);

        else

            $display(
                "PASS: tiempo=%0t RD1=%h RD2=%h",
                $time, o_rdata1, o_rdata2);

    endtask

    // Tarea para escribir un registro
    task write_register(
        input logic [4:0] address,
        input logic [31:0] data
    );

        @(negedge i_clk);

        i_we = 1;
        i_rd = address;
        i_wdata = data;

        @(posedge i_clk);
        #1;

        i_we = 0;

    endtask

    initial begin

        $dumpfile("results/register_file.vcd");
        $dumpvars(0, tb_register_file);

        i_rst_n = 1;
        i_we = 0;
        i_rs1 = 0;
        i_rs2 = 0;
        i_rd = 0;
        i_wdata = 0;

        // Prueba 1: reset asincrono
        #2;
        i_rst_n = 0;

        #1;
        check(32'd0, 32'd0);

        @(negedge i_clk);
        i_rst_n = 1;

        // Prueba 2: registros inicializados
        i_rs1 = 5'd1;
        i_rs2 = 5'd31;

        #1;
        check(32'd0, 32'd0);

        // Prueba 3: escritura en x1
        write_register(5'd1, 32'h12345678);

        i_rs1 = 5'd1;
        i_rs2 = 5'd0;

        #1;
        check(32'h12345678, 32'd0);

        // Prueba 4: escritura en x2
        write_register(5'd2, 32'hABCDEF12);

        i_rs1 = 5'd1;
        i_rs2 = 5'd2;

        #1;
        check(32'h12345678, 32'hABCDEF12);

        // Prueba 5: intento de escritura en x0
        write_register(5'd0, 32'hFFFFFFFF);

        i_rs1 = 5'd0;
        i_rs2 = 5'd0;

        #1;
        check(32'd0, 32'd0);

        // Prueba 6: escritura en x31
        write_register(5'd31, 32'h55555555);

        i_rs1 = 5'd31;
        i_rs2 = 5'd1;

        #1;
        check(32'h55555555, 32'h12345678);

        // Prueba 7: escritura deshabilitada
        @(negedge i_clk);

        i_we = 0;
        i_rd = 5'd1;
        i_wdata = 32'hFFFFFFFF;

        @(posedge i_clk);
        #1;

        i_rs1 = 5'd1;
        i_rs2 = 5'd2;

        #1;
        check(32'h12345678, 32'hABCDEF12);

        // Prueba 8: bypass en puerto 1
        @(negedge i_clk);

        i_we = 1;
        i_rd = 5'd1;
        i_wdata = 32'h11111111;

        i_rs1 = 5'd1;
        i_rs2 = 5'd2;

        #1;
        check(32'h11111111, 32'hABCDEF12);

        // Prueba 9: bypass en puerto 2
        i_rs1 = 5'd2;
        i_rs2 = 5'd1;

        #1;
        check(32'hABCDEF12, 32'h11111111);

        // Prueba 10: bypass simultaneo
        i_rs1 = 5'd1;
        i_rs2 = 5'd1;

        #1;
        check(32'h11111111, 32'h11111111);

        // Prueba 11: dato almacenado
        @(posedge i_clk);
        #1;

        i_we = 0;

        #1;
        check(32'h11111111, 32'h11111111);

        // Prueba 12: x0 protegido del bypass
        @(negedge i_clk);

        i_we = 1;
        i_rd = 5'd0;
        i_wdata = 32'hFFFFFFFF;

        i_rs1 = 5'd0;
        i_rs2 = 5'd0;

        #1;
        check(32'd0, 32'd0);

        // Prueba 13: reset con datos almacenados
        i_we = 0;
        i_rst_n = 0;

        i_rs1 = 5'd1;
        i_rs2 = 5'd31;

        #1;
        check(32'd0, 32'd0);

        // Prueba 14: comprobar borrado real
        @(negedge i_clk);
        i_rst_n = 1;

        #1;
        check(32'd0, 32'd0);

        $display("------------------------------");
        $display("ALL REGISTER FILE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule   