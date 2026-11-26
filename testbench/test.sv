`timescale 1ns/1ps

module test;

    logic clk = 0;

    always #5 clk = ~clk;

    initial begin

        $dumpfile("test.vcd");
        $dumpvars(0, test);

        $display("Iniciando simulacion");

        #100;

        $display("Simulacion finalizada");
        $finish;

    end

endmodule