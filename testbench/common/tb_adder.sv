`timescale 1ns/1ps

module tb_adder;

    parameter WIDTH = 32;

    logic [WIDTH-1:0] i_a;
    logic [WIDTH-1:0] i_b;
    logic [WIDTH-1:0] o_sum;

    adder #(
        .WIDTH(WIDTH)
    ) dut (
        .i_a(i_a),
        .i_b(i_b),
        .o_sum(o_sum)
    );

    // Verificacion automatica
    task check(input logic [WIDTH-1:0] expected);

        if (o_sum !== expected)
            $fatal(1, "Error: esperado=%h obtenido=%h",
                   expected, o_sum);
        else
            $display("PASS: tiempo=%0t resultado=%h",
                     $time, o_sum);

    endtask

    initial begin

        $dumpfile("results/adder.vcd");
        $dumpvars(0, tb_adder);

        // Prueba 1: suma de ceros
        i_a = 32'd0;
        i_b = 32'd0;

        #10;
        check(32'd0);

        // Prueba 2: suma de positivos
        i_a = 32'd10;
        i_b = 32'd20;

        #10;
        check(32'd30);

        // Prueba 3: incremento del PC
        i_a = 32'h00000100;
        i_b = 32'd4;

        #10;
        check(32'h00000104);

        // Prueba 4: inmediato positivo
        i_a = 32'h00000100;
        i_b = 32'd16;

        #10;
        check(32'h00000110);

        // Prueba 5: inmediato negativo
        i_a = 32'h00000100;
        i_b = -32'sd16;

        #10;
        check(32'h000000F0);

        // Prueba 6: suma con numero negativo
        i_a = -32'sd5;
        i_b = 32'd10;

        #10;
        check(32'd5);

        // Prueba 7: desbordamiento
        i_a = 32'hFFFFFFFF;
        i_b = 32'd1;

        #10;
        check(32'h00000000);

        // Prueba 8: desbordamiento con signo
        i_a = 32'h7FFFFFFF;
        i_b = 32'd1;

        #10;
        check(32'h80000000);

        // Prueba 9: suma de negativos
        i_a = -32'sd10;
        i_b = -32'sd20;

        #10;
        check(32'hFFFFFFE2);

        // Prueba 10: suma hexadecimal
        i_a = 32'h12345678;
        i_b = 32'h11111111;

        #10;
        check(32'h23456789);

        $display("------------------------------");
        $display("ALL ADDER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
