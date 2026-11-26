`timescale 1ns/1ps

module tb_instruction_memory;

    logic [31:0] i_addr;
    logic [31:0] o_instr;

    instruction_memory dut (
        .i_addr(i_addr),
        .o_instr(o_instr)
    );

    // Verificacion automatica
    task check(
        input logic [31:0] address,
        input logic [31:0] expected
    );

        i_addr = address;

        #10;

        if (o_instr !== expected)

            $fatal(1,
                "FAIL: addr=%h esperado=%h obtenido=%h",
                address, expected, o_instr);

        else

            $display(
                "PASS: addr=%h instr=%h",
                address, o_instr);

    endtask

    initial begin

        $dumpfile("results/instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);

        // Inicializar toda la memoria con NOP
        for (int i = 0; i < 1024; i++) begin

            dut.memory[i] = 32'h00000013;

        end

        // Cargar programa de prueba
        $readmemh(
            "programs/instruction_memory_test.hex",
            dut.memory,
            0,
            7
        );

        // Colocar instruccion en la ultima posicion
        dut.memory[1023] = 32'h123450B7;

        // Lectura secuencial
        check(32'h00000000, 32'h00A00093);
        check(32'h00000004, 32'h01400113);
        check(32'h00000008, 32'h002081B3);
        check(32'h0000000C, 32'h40110233);
        check(32'h00000010, 32'h00302023);
        check(32'h00000014, 32'h00002283);
        check(32'h00000018, 32'h00000463);
        check(32'h0000001C, 32'h00000013);

        // Lectura no secuencial
        check(32'h00000008, 32'h002081B3);
        check(32'h00000000, 32'h00A00093);

        // Posicion sin programa
        check(32'h00000100, 32'h00000013);

        // Ultima direccion valida
        check(32'h00000FFC, 32'h123450B7);

        // Direcciones fuera de rango
        check(32'h00001000, 32'h00000013);
        check(32'hFFFFFFFF, 32'h00000013);
        check(32'h80000000, 32'h00000013);

        // Direcciones desalineadas
        check(32'h00000001, 32'h00000013);
        check(32'h00000002, 32'h00000013);
        check(32'h00000003, 32'h00000013);
        check(32'h00000FFE, 32'h00000013);

        $display("------------------------------");
        $display("ALL INSTRUCTION MEMORY TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule