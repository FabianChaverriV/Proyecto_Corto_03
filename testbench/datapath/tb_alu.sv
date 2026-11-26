`timescale 1ns/1ps

module tb_alu;

    logic [31:0] i_a;
    logic [31:0] i_b;
    logic [3:0] i_alu_op;
    logic [31:0] o_result;

    alu dut (
        .i_a(i_a),
        .i_b(i_b),
        .i_alu_op(i_alu_op),
        .o_result(o_result)
    );

    // Tarea de verificacion automatica
    task check(
        input logic [3:0] op,
        input logic [31:0] a,
        input logic [31:0] b,
        input logic [31:0] expected
    );

        i_alu_op = op;
        i_a = a;
        i_b = b;

        #10;

        if (o_result !== expected)
            $fatal(1,
                "FAIL: op=%d A=%h B=%h esperado=%h obtenido=%h",
                op, a, b, expected, o_result);
        else
            $display(
                "PASS: op=%d A=%h B=%h resultado=%h",
                op, a, b, o_result);

    endtask

    initial begin

        $dumpfile("results/alu.vcd");
        $dumpvars(0, tb_alu);

        // ADD
        check(4'd0, 32'd10, 32'd20, 32'd30);
        check(4'd0, -32'sd5, 32'd10, 32'd5);
        check(4'd0, 32'hFFFFFFFF, 32'd1, 32'd0);

        // SUB
        check(4'd1, 32'd20, 32'd5, 32'd15);
        check(4'd1, 32'd5, 32'd20, -32'sd15);

        // SLL
        check(4'd2, 32'd1, 32'd4, 32'd16);
        check(4'd2, 32'd1, 32'd31, 32'h80000000);

        // SLT
        check(4'd3, 32'd5, 32'd10, 32'd1);
        check(4'd3, 32'd10, 32'd5, 32'd0);
        check(4'd3, -32'sd5, 32'd1, 32'd1);
        check(4'd3, 32'd5, 32'd5, 32'd0);

        // SLTU
        check(4'd4, 32'd5, 32'd10, 32'd1);
        check(4'd4, 32'hFFFFFFFF, 32'd1, 32'd0);

        // XOR
        check(4'd5, 32'hAAAAAAAA,
                    32'h55555555, 32'hFFFFFFFF);

        // SRL
        check(4'd6, 32'd16, 32'd2, 32'd4);
        check(4'd6, 32'h80000000,
                    32'd1, 32'h40000000);

        // SRA
        check(4'd7, -32'sd16, 32'd2, -32'sd4);
        check(4'd7, 32'h80000000,
                    32'd1, 32'hC0000000);

        // OR
        check(4'd8, 32'hAAAA0000,
                    32'h00005555, 32'hAAAA5555);

        // AND
        check(4'd9, 32'hFFFFFFFF,
                    32'h12345678, 32'h12345678);

        // PASS_B
        check(4'd10, 32'hFFFFFFFF,
                     32'h12345000, 32'h12345000);

        // Verificar que solo se utilizan 5 bits
        // del operando B para desplazamientos
        check(4'd2, 32'd1, 32'd32, 32'd1);
        check(4'd6, 32'd16, 32'd34, 32'd4);
        check(4'd7, -32'sd16, 32'd34, -32'sd4);

        // Operaciones reservadas
        for (int op = 11; op < 16; op++) begin
            check(op[3:0], 32'd10, 32'd20, 32'd0);
        end

        $display("------------------------------");
        $display("ALL ALU TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule