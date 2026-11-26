`timescale 1ns/1ps

module tb_immediate_generator;

    logic [31:0] i_instr;
    logic [31:0] o_imm;

    immediate_generator dut (
        .i_instr(i_instr),
        .o_imm(o_imm)
    );

    // Verificacion automatica
    task check(
        input logic [31:0] instr,
        input logic [31:0] expected
    );

        i_instr = instr;

        #10;

        if (o_imm !== expected)

            $fatal(1,
                "FAIL: instr=%h esperado=%h obtenido=%h",
                instr, expected, o_imm);

        else

            $display(
                "PASS: instr=%h inmediato=%h",
                instr, o_imm);

    endtask

    initial begin

        $dumpfile("results/immediate_generator.vcd");
        $dumpvars(0, tb_immediate_generator);

        // FORMATO I

        // ADDI x1, x0, 10
        check(32'h00A00093, 32'd10);

        // ADDI x1, x0, -5
        check(32'hFFB00093, -32'sd5);

        // ADDI x1, x0, 2047
        check(32'h7FF00093, 32'd2047);

        // ADDI x1, x0, -2048
        check(32'h80000093, -32'sd2048);

        // LW x2, 16(x1)
        check(32'h0100A103, 32'd16);

        // JALR x1, 8(x2)
        check(32'h008100E7, 32'd8);

        // FORMATO S

        // SW x2, 20(x1)
        check(32'h0020AA23, 32'd20);

        // SW x2, -4(x1)
        check(32'hFE20AE23, -32'sd4);

        // SW x2, 2047(x1)
        check(32'h7E20AFA3, 32'd2047);

        // SW x2, -2048(x1)
        check(32'h8020A023, -32'sd2048);

        // FORMATO B

        // BEQ x0, x0, 8
        check(32'h00000463, 32'd8);

        // BEQ x0, x0, -4
        check(32'hFE000EE3, -32'sd4);

        // BEQ x0, x0, 2048
        check(32'h000000E3, 32'd2048);

        // BEQ x0, x0, -4096
        check(32'h80000063, -32'sd4096);

        // FORMATO U

        // LUI x1, 0x12345
        check(32'h123450B7, 32'h12345000);

        // AUIPC x1, 0xABCDE
        check(32'hABCDE097, 32'hABCDE000);

        // LUI x1, 0xFFFFF
        check(32'hFFFFF0B7, 32'hFFFFF000);

        // FORMATO J

        // JAL x1, 8
        check(32'h008000EF, 32'd8);

        // JAL x1, -4
        check(32'hFFDFF0EF, -32'sd4);

        // JAL x1, 2048
        check(32'h001000EF, 32'd2048);

        // JAL x1, 4096
        check(32'h000010EF, 32'd4096);

        // JAL x1, -1048576
        check(32'h800000EF, -32'sd1048576);

        // FORMATO R

        // ADD x1, x2, x3
        check(32'h003100B3, 32'd0);

        // Opcode no soportado
        check(32'hFFFFFFFF, 32'd0);

        $display("------------------------------");
        $display("ALL IMMEDIATE GENERATOR TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule