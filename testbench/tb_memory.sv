`timescale 1ns/1ps

module tb_memory;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer stalls = 0;
    integer mispredictions = 0;
    integer loads = 0;
    integer stores = 0;

    rv32i_pipeline dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    task check(
        input logic condition,
        input string description
    );

        if (condition !== 1'b1)
            $fatal(1, "FAIL: %s", description);

        tests = tests + 1;

        $display(
            "PASS: test=%0d %s",
            tests,
            description
        );

    endtask

    // Verificar un registro
    task check_reg(
        input integer reg_num,
        input logic [31:0] expected
    );

        check(
            dut.id_unit.rf.registers[reg_num]
                === expected,

            $sformatf(
                "x%0d = %h",
                reg_num,
                expected
            )
        );

    endtask

    // Leer una palabra de memoria
    function automatic logic [31:0] read_word(
        input integer address
    );

        read_word = {
            dut.mem_unit.dmem.memory[address + 3],
            dut.mem_unit.dmem.memory[address + 2],
            dut.mem_unit.dmem.memory[address + 1],
            dut.mem_unit.dmem.memory[address]
        };

    endfunction

    // Monitor de memoria
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (dut.stall_pc)
                stalls = stalls + 1;

            if (dut.mispredict)
                mispredictions =
                    mispredictions + 1;

            if (dut.ex_mem_valid) begin

                if (dut.ex_mem_mem_read) begin

                    loads = loads + 1;

                    $display(
                        "LOAD: ADDR=%h SIZE=%b",
                        dut.ex_mem_alu_result,
                        dut.ex_mem_mem_size
                    );

                end

                if (dut.ex_mem_mem_write) begin

                    stores = stores + 1;

                    $display(
                        "STORE: ADDR=%h DATA=%h SIZE=%b",
                        dut.ex_mem_alu_result,
                        dut.ex_mem_store_data,
                        dut.ex_mem_mem_size
                    );

                    // Store de trayectoria incorrecta
                    if (dut.ex_mem_alu_result == 8)
                        $fatal(
                            1,
                            "Wrong-path store reached MEM"
                        );

                end

            end

            // Los Loads invalidos no deben escribir
            if (
                dut.wb_we &&
                (
                    dut.wb_rd == 12 ||
                    dut.wb_rd == 15
                )
            )
                $fatal(
                    1,
                    "Invalid load reached WB"
                );

        end

    end

    initial begin

        $dumpfile("results/memory.vcd");
        $dumpvars(0, tb_memory);

        i_rst_n = 0;

        // Inicializar memoria de instrucciones
        for (int i = 0; i < 1024; i++)
            dut.if_unit.imem.memory[i] =
                32'h00000013;

        // Inicializar memoria de datos
        for (int i = 0; i < 4096; i++)
            dut.mem_unit.dmem.memory[i] = 0;

        // Cargar programa
        $readmemh(
            "programs/memory_test.hex",
            dut.if_unit.imem.memory,
            0,
            27
        );

        #2;

        @(negedge i_clk);
        i_rst_n = 1;

        repeat (100) @(posedge i_clk);

        #1;

        // 1 a 18. Verificar registros

        check_reg(0,  32'h00000000);
        check_reg(1,  32'h12345680);
        check_reg(2,  32'hFFFFFF80);
        check_reg(3,  32'h00000080);
        check_reg(4,  32'h00005680);
        check_reg(5,  32'h00005680);
        check_reg(6,  32'h12345680);
        check_reg(7,  32'hFFFFFFFF);
        check_reg(8,  32'h1234FF80);
        check_reg(9,  32'hFFFFFF80);
        check_reg(10, 32'hFFFFFFFF);
        check_reg(11, 32'h0000FFFF);
        check_reg(12, 32'h00000000);
        check_reg(13, 32'hFFFFFF80);
        check_reg(14, 32'd4092);
        check_reg(15, 32'h00000000);
        check_reg(16, 32'h12345680);
        check_reg(17, 32'd42);

        // 19. Palabra modificada por SB y SH
        check(
            read_word(0) == 32'hFFFFFF80,
            "SB y SH correctos"
        );

        // 20 a 23. Little Endian
        check(
            dut.mem_unit.dmem.memory[0] == 8'h80,
            "Little Endian byte 0"
        );

        check(
            dut.mem_unit.dmem.memory[1] == 8'hFF,
            "Little Endian byte 1"
        );

        check(
            dut.mem_unit.dmem.memory[2] == 8'hFF,
            "Little Endian byte 2"
        );

        check(
            dut.mem_unit.dmem.memory[3] == 8'hFF,
            "Little Endian byte 3"
        );

        // 24. Store desalineado no modifica memoria
        check(
            read_word(4) == 32'd0,
            "Store desalineado rechazado"
        );

        // 25. Store especulativo eliminado
        check(
            read_word(8) == 32'd0,
            "Wrong-path store eliminado"
        );

        // 26. Ultima palabra valida
        check(
            read_word(4092) == 32'h12345680,
            "Limite superior de memoria"
        );

        // 27 a 30. Little Endian al final de memoria
        check(
            dut.mem_unit.dmem.memory[4092] == 8'h80,
            "Ultima palabra byte 0"
        );

        check(
            dut.mem_unit.dmem.memory[4093] == 8'h56,
            "Ultima palabra byte 1"
        );

        check(
            dut.mem_unit.dmem.memory[4094] == 8'h34,
            "Ultima palabra byte 2"
        );

        check(
            dut.mem_unit.dmem.memory[4095] == 8'h12,
            "Ultima palabra byte 3"
        );

        // 31. Sin stalls innecesarios
        check(
            stalls == 0,
            "Sin stalls innecesarios"
        );

        // 32. Correccion del branch
        check(
            mispredictions == 1,
            "Una prediccion incorrecta"
        );

        // 33. Cantidad de Loads
        check(
            loads == 13,
            "Cantidad correcta de Loads"
        );

        // 34. Cantidad de Stores
        check(
            stores == 6,
            "Cantidad correcta de Stores"
        );

        // 35. Final del programa
        check(
            dut.fetch_pc == 108,
            "Programa llega al bucle final"
        );

        $display("------------------------------");
        $display("LOADS: %0d", loads);
        $display("STORES: %0d", stores);
        $display("STALLS: %0d", stalls);
        $display("MISPREDICTIONS: %0d", mispredictions);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL MEMORY TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule