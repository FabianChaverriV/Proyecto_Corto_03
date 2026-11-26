`timescale 1ns/1ps

module tb_mux3;

    parameter WIDTH = 32;

    logic [WIDTH-1:0] i_d0;
    logic [WIDTH-1:0] i_d1;
    logic [WIDTH-1:0] i_d2;
    logic [1:0] i_sel;
    logic [WIDTH-1:0] o_y;

    mux3 #(
        .WIDTH(WIDTH)
    ) dut (
        .i_d0(i_d0),
        .i_d1(i_d1),
        .i_d2(i_d2),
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

        $dumpfile("results/mux3.vcd");
        $dumpvars(0, tb_mux3);

        i_d0 = 32'h12345678;
        i_d1 = 32'hABCDEF12;
        i_d2 = 32'h55555555;

        // Prueba 1: seleccionar entrada 0
        i_sel = 2'b00;

        #10;
        check(32'h12345678);

        // Prueba 2: seleccionar entrada 1
        i_sel = 2'b01;

        #10;
        check(32'hABCDEF12);

        // Prueba 3: seleccionar entrada 2
        i_sel = 2'b10;

        #10;
        check(32'h55555555);

        // Prueba 4: selector reservado
        i_sel = 2'b11;

        #10;
        check(32'h00000000);

        // Prueba 5: modificar entrada seleccionada
        i_sel = 2'b10;
        i_d2 = 32'hFFFFFFFF;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 6: modificar entradas no seleccionadas
        i_d0 = 32'h11111111;
        i_d1 = 32'h22222222;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 7: regresar a entrada 0
        i_sel = 2'b00;

        #10;
        check(32'h11111111);

        // Prueba 8: regresar a entrada 1
        i_sel = 2'b01;

        #10;
        check(32'h22222222);

        $display("------------------------------");
        $display("ALL MUX3 TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
