`timescale 1ns/1ps

module tb_register;

    parameter WIDTH = 32;

    logic i_clk;
    logic i_rst_n;
    logic i_en;
    logic i_clear;
    logic [WIDTH-1:0] i_d;
    logic [WIDTH-1:0] o_q;

    register #(
        .WIDTH(WIDTH)
    ) dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_en),
        .i_clear(i_clear),
        .i_d(i_d),
        .o_q(o_q)
    );

    // Generacion del reloj
    initial i_clk = 0;

    always #5 i_clk = ~i_clk;

    // Verificacion automatica
    task check(input logic [WIDTH-1:0] expected);
        if (o_q !== expected)
            $fatal(1, "Error: esperado=%h obtenido=%h",
                   expected, o_q);
        else
            $display("PASS: tiempo=%0t resultado=%h",
                     $time, o_q);
    endtask

    initial begin

        $dumpfile("results/register.vcd");
        $dumpvars(0, tb_register);

        i_rst_n = 1;
        i_en = 0;
        i_clear = 0;
        i_d = 0;

        // Prueba 1: reset asincrono
        #2;
        i_rst_n = 0;
        #1;
        check('0);

        // Prueba 2: escritura
        @(negedge i_clk);
        i_rst_n = 1;
        i_en = 1;
        i_d = 32'h12345678;

        @(posedge i_clk);
        #1;
        check(32'h12345678);

        // Prueba 3: retencion
        @(negedge i_clk);
        i_en = 0;
        i_d = 32'hABCDEF12;

        @(posedge i_clk);
        #1;
        check(32'h12345678);

        // Prueba 4: nueva escritura
        @(negedge i_clk);
        i_en = 1;

        @(posedge i_clk);
        #1;
        check(32'hABCDEF12);

        // Prueba 5: clear sincronico
        // Tiene prioridad sobre enable
        @(negedge i_clk);
        i_clear = 1;
        i_en = 1;
        i_d = 32'hFFFFFFFF;

        #1;
        check(32'hABCDEF12);

        @(posedge i_clk);
        #1;
        check('0);

        // Prueba 6: recuperar escritura
        @(negedge i_clk);
        i_clear = 0;
        i_en = 1;
        i_d = 32'hFFFFFFFF;

        @(posedge i_clk);
        #1;
        check(32'hFFFFFFFF);

        // Prueba 7: reset entre flancos
        // Reset tiene prioridad sobre clear y enable
        #1;
        i_clear = 1;
        i_rst_n = 0;

        #1;
        check('0);

        $display("------------------------------");
        $display("ALL REGISTER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule