`timescale 1ns/1ps

module tb_branch_comparator;

    logic [31:0] i_a;
    logic [31:0] i_b;
    logic [2:0] i_funct3;
    logic o_taken;

    branch_comparator dut (
        .i_a(i_a),
        .i_b(i_b),
        .i_funct3(i_funct3),
        .o_taken(o_taken)
    );

    // Verificacion automatica
    task check(
        input logic [2:0] funct3,
        input logic [31:0] a,
        input logic [31:0] b,
        input logic expected
    );

        i_funct3 = funct3;
        i_a = a;
        i_b = b;

        #10;

        if (o_taken !== expected)

            $fatal(1,
                "FAIL: funct3=%b A=%h B=%h esperado=%b obtenido=%b",
                funct3, a, b, expected, o_taken);

        else

            $display(
                "PASS: funct3=%b A=%h B=%h taken=%b",
                funct3, a, b, o_taken);

    endtask

    initial begin

        $dumpfile("results/branch_comparator.vcd");
        $dumpvars(0, tb_branch_comparator);

        // BEQ
        check(3'b000, 32'd10, 32'd10, 1);
        check(3'b000, 32'd10, 32'd20, 0);
        check(3'b000, 32'hFFFFFFFF, 32'hFFFFFFFF, 1);
        check(3'b000, 32'd0, 32'd0, 1);

        // BNE
        check(3'b001, 32'd10, 32'd20, 1);
        check(3'b001, 32'd10, 32'd10, 0);
        check(3'b001, 32'hFFFFFFFF, 32'd0, 1);

        // BLT: comparacion con signo
        check(3'b100, 32'd5, 32'd10, 1);
        check(3'b100, 32'd10, 32'd5, 0);
        check(3'b100, 32'd5, 32'd5, 0);
        check(3'b100, -32'sd5, 32'd10, 1);
        check(3'b100, -32'sd5, -32'sd10, 0);
        check(3'b100, 32'h80000000, 32'h7FFFFFFF, 1);

        // BGE: comparacion con signo
        check(3'b101, 32'd10, 32'd5, 1);
        check(3'b101, 32'd5, 32'd10, 0);
        check(3'b101, 32'd5, 32'd5, 1);
        check(3'b101, -32'sd5, -32'sd10, 1);
        check(3'b101, -32'sd5, 32'd10, 0);
        check(3'b101, 32'h7FFFFFFF, 32'h80000000, 1);

        // BLTU: comparacion sin signo
        check(3'b110, 32'd5, 32'd10, 1);
        check(3'b110, 32'd10, 32'd5, 0);
        check(3'b110, 32'd5, 32'd5, 0);
        check(3'b110, 32'hFFFFFFFF, 32'd1, 0);
        check(3'b110, 32'd1, 32'hFFFFFFFF, 1);

        // BGEU: comparacion sin signo
        check(3'b111, 32'd10, 32'd5, 1);
        check(3'b111, 32'd5, 32'd10, 0);
        check(3'b111, 32'd5, 32'd5, 1);
        check(3'b111, 32'hFFFFFFFF, 32'd1, 1);
        check(3'b111, 32'd1, 32'hFFFFFFFF, 0);

        // Codigos funct3 no soportados
        check(3'b010, 32'd10, 32'd10, 0);
        check(3'b011, 32'd10, 32'd20, 0);

        $display("------------------------------");
        $display("ALL BRANCH COMPARATOR TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
