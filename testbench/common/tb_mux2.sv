`timescale 1ns/1ps

module tb_mux2;

    parameter WIDTH = 32;

    logic [WIDTH-1:0] i_d0;
    logic [WIDTH-1:0] i_d1;
    logic i_sel;
    logic [WIDTH-1:0] o_y;

    mux2 #(
        .WIDTH(WIDTH)
    ) dut (
        .i_d0(i_d0),
        .i_d1(i_d1),
        .i_sel(i_sel),
        .o_y(o_y)
    );

    // Verificacion automatica
    task check(input logic [WIDTH-1:0] expected);

        if (o_y !== expected)
            $fatal(1, "Error: esperado=%h obtenido=%h",
                   expected, o_y);
        else
            $display("PASS: tiempo=%0t resultado=%h",
                     $time, o_y);

    endtask

    initial begin

        $dumpfile("results/mux2.vcd");
        $dumpvars(0, tb_mux2);

        // Prueba 1: seleccionar entrada 0
        i_d0 = 32'h12345678;
        i_d1 = 32'hABCDEF12;
        i_sel = 0;

        #10;
        check(32'h12345678);

        // Prueba 2: seleccionar entrada 1
        i_sel = 1;

        #10;
        check(32'hABCDEF12);

        // Prueba 3: modificar entrada seleccionada
        i_d1 = 32'hFFFFFFFF;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 4: modificar entrada no seleccionada
        i_d0 = 32'h00000000;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 5: regresar a entrada 0
        i_sel = 0;

        #10;
        check(32'h00000000);

        // Prueba 6: modificar entrada 0
        i_d0 = 32'h55555555;

        #10;
        check(32'h55555555);

        $display("------------------------------");
        $display("ALL MUX2 TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule