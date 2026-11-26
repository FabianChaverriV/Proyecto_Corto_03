`timescale 1ns/1ps

module tb_mux4;

    parameter WIDTH = 32;

    logic [WIDTH-1:0] i_d0;
    logic [WIDTH-1:0] i_d1;
    logic [WIDTH-1:0] i_d2;
    logic [WIDTH-1:0] i_d3;
    logic [1:0] i_sel;
    logic [WIDTH-1:0] o_y;

    mux4 #(
        .WIDTH(WIDTH)
    ) dut (
        .i_d0(i_d0),
        .i_d1(i_d1),
        .i_d2(i_d2),
        .i_d3(i_d3),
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

        $dumpfile("results/mux4.vcd");
        $dumpvars(0, tb_mux4);

        i_d0 = 32'h11111111;
        i_d1 = 32'h22222222;
        i_d2 = 32'h33333333;
        i_d3 = 32'h44444444;

        // Prueba 1: seleccionar entrada 0
        i_sel = 2'b00;

        #10;
        check(32'h11111111);

        // Prueba 2: seleccionar entrada 1
        i_sel = 2'b01;

        #10;
        check(32'h22222222);

        // Prueba 3: seleccionar entrada 2
        i_sel = 2'b10;

        #10;
        check(32'h33333333);

        // Prueba 4: seleccionar entrada 3
        i_sel = 2'b11;

        #10;
        check(32'h44444444);

        // Prueba 5: modificar entrada seleccionada
        i_d3 = 32'hFFFFFFFF;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 6: modificar entradas no seleccionadas
        i_d0 = 32'hAAAAAAAA;
        i_d1 = 32'hBBBBBBBB;
        i_d2 = 32'hCCCCCCCC;

        #10;
        check(32'hFFFFFFFF);

        // Prueba 7: regresar a entrada 0
        i_sel = 2'b00;

        #10;
        check(32'hAAAAAAAA);

        // Prueba 8: regresar a entrada 1
        i_sel = 2'b01;

        #10;
        check(32'hBBBBBBBB);

        // Prueba 9: regresar a entrada 2
        i_sel = 2'b10;

        #10;
        check(32'hCCCCCCCC);

        // Prueba 10: selector desconocido
        i_sel = 2'bxx;

        #10;
        check(32'h00000000);

        $display("------------------------------");
        $display("ALL MUX4 TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule