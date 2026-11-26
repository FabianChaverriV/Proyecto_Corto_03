`timescale 1ns/1ps

module tb_control_unit;

    logic [31:0] i_instr;

    logic o_legal;
    logic o_uses_rs1;
    logic o_uses_rs2;
    logic o_reg_write;
    logic o_mem_read;
    logic o_mem_write;
    logic o_mem_unsigned;
    logic o_alu_src_imm;
    logic o_branch;

    logic [3:0] o_alu_op;
    logic [1:0] o_result_src;
    logic [1:0] o_mem_size;
    logic [1:0] o_jump;

    integer tests = 0;

    control_unit dut (
        .i_instr(i_instr),
        .o_legal(o_legal),
        .o_uses_rs1(o_uses_rs1),
        .o_uses_rs2(o_uses_rs2),
        .o_reg_write(o_reg_write),
        .o_mem_read(o_mem_read),
        .o_mem_write(o_mem_write),
        .o_mem_unsigned(o_mem_unsigned),
        .o_alu_src_imm(o_alu_src_imm),
        .o_branch(o_branch),
        .o_alu_op(o_alu_op),
        .o_result_src(o_result_src),
        .o_mem_size(o_mem_size),
        .o_jump(o_jump)
    );

    task check(
        input logic [31:0] instr,
        input logic legal,
        input logic rs1,
        input logic rs2,
        input logic reg_write,
        input logic mem_read,
        input logic mem_write,
        input logic mem_unsigned,
        input logic alu_src,
        input logic branch,
        input logic [3:0] alu_op,
        input logic [1:0] result_src,
        input logic [1:0] mem_size,
        input logic [1:0] jump
    );

        i_instr = instr;

        #10;

        if ({
            o_legal,
            o_uses_rs1,
            o_uses_rs2,
            o_reg_write,
            o_mem_read,
            o_mem_write,
            o_mem_unsigned,
            o_alu_src_imm,
            o_branch,
            o_alu_op,
            o_result_src,
            o_mem_size,
            o_jump
        } !== {
            legal,
            rs1,
            rs2,
            reg_write,
            mem_read,
            mem_write,
            mem_unsigned,
            alu_src,
            branch,
            alu_op,
            result_src,
            mem_size,
            jump
        }) begin

            $fatal(1, "FAIL: instr=%h", instr);

        end

        tests = tests + 1;

        $display(
            "PASS: instr=%h legal=%b ALUOp=%d",
            instr, o_legal, o_alu_op);

    endtask

    // Pruebas de instrucciones tipo R
    task check_r(
        input logic [31:0] instr,
        input logic [3:0] alu_op
    );

        check(instr, 1,1,1,1,0,0,0,0,0,
              alu_op, 0,2,0);

    endtask

    // Pruebas de instrucciones tipo I
    task check_i(
        input logic [31:0] instr,
        input logic [3:0] alu_op
    );

        check(instr, 1,1,0,1,0,0,0,1,0,
              alu_op, 0,2,0);

    endtask

    // Pruebas de LOAD
    task check_load(
        input logic [31:0] instr,
        input logic [1:0] size,
        input logic unsigned_load
    );

        check(instr, 1,1,0,1,1,0,unsigned_load,1,0,
              0,1,size,0);

    endtask

    // Pruebas de STORE
    task check_store(
        input logic [31:0] instr,
        input logic [1:0] size
    );

        check(instr, 1,1,1,0,0,1,0,1,0,
              0,0,size,0);

    endtask

    // Pruebas de BRANCH
    task check_branch(
        input logic [31:0] instr
    );

        check(instr, 1,1,1,0,0,0,0,0,1,
              0,0,2,0);

    endtask

    // Pruebas de instrucciones ilegales
    task check_illegal(
        input logic [31:0] instr
    );

        check(instr, 0,0,0,0,0,0,0,0,0,
              0,0,2,0);

    endtask

    initial begin

        $dumpfile("results/control_unit.vcd");
        $dumpvars(0, tb_control_unit);

        // FORMATO R

        check_r(32'h003100B3, 0); // ADD
        check_r(32'h403100B3, 1); // SUB
        check_r(32'h003110B3, 2); // SLL
        check_r(32'h003120B3, 3); // SLT
        check_r(32'h003130B3, 4); // SLTU
        check_r(32'h003140B3, 5); // XOR
        check_r(32'h003150B3, 6); // SRL
        check_r(32'h403150B3, 7); // SRA
        check_r(32'h003160B3, 8); // OR
        check_r(32'h003170B3, 9); // AND

        // FORMATO I

        check_i(32'h00510093, 0); // ADDI
        check_i(32'h00512093, 3); // SLTI
        check_i(32'h00513093, 4); // SLTIU
        check_i(32'h00514093, 5); // XORI
        check_i(32'h00516093, 8); // ORI
        check_i(32'h00517093, 9); // ANDI
        check_i(32'h00511093, 2); // SLLI
        check_i(32'h00515093, 6); // SRLI
        check_i(32'h40515093, 7); // SRAI

        // LOAD

        check_load(32'h01010083, 0,0); // LB
        check_load(32'h01011083, 1,0); // LH
        check_load(32'h01012083, 2,0); // LW
        check_load(32'h01014083, 0,1); // LBU
        check_load(32'h01015083, 1,1); // LHU

        // STORE

        check_store(32'h00310823, 0); // SB
        check_store(32'h00311823, 1); // SH
        check_store(32'h00312823, 2); // SW

        // BRANCH

        check_branch(32'h00310463); // BEQ
        check_branch(32'h00311463); // BNE
        check_branch(32'h00314463); // BLT
        check_branch(32'h00315463); // BGE
        check_branch(32'h00316463); // BLTU
        check_branch(32'h00317463); // BGEU

        // LUI

        check(32'h123450B7,
              1,0,0,1,0,0,0,1,0,
              10,0,2,0);

        // AUIPC

        check(32'h12345097,
              1,0,0,1,0,0,0,1,0,
              0,3,2,0);

        // JAL

        check(32'h008000EF,
              1,0,0,1,0,0,0,0,0,
              0,2,2,1);

        // JALR

        check(32'h008100E7,
              1,1,0,1,0,0,0,1,0,
              0,2,2,2);

        // PRUEBAS ADICIONALES

        check_i(32'h00000013, 0); // NOP
        check_i(32'hFFF10093, 0); // ADDI negativo

        // INSTRUCCIONES ILEGALES

        check_illegal(32'hFFFFFFFF);
        check_illegal(32'h00000000);

        // MUL: extension M no soportada
        check_illegal(32'h023100B3);

        // funct7 invalido
        check_illegal(32'h403110B3);

        // SLLI invalido
        check_illegal(32'h40511093);

        // SRLI/SRAI invalido
        check_illegal(32'h02515093);

        // LOAD invalido
        check_illegal(32'h01013083);

        // STORE invalido
        check_illegal(32'h00313823);

        // BRANCH invalido
        check_illegal(32'h00312463);
        check_illegal(32'h00313463);

        // JALR invalido
        check_illegal(32'h008110E7);

        // ECALL y EBREAK
        check_illegal(32'h00000073);
        check_illegal(32'h00100073);

        // FENCE no soportado
        check_illegal(32'h0000000F);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL CONTROL UNIT TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule