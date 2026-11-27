`timescale 1ns/1ps

module tb_rv32i_pipeline;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer cycles = 0;

    integer stall_count = 0;
    integer mispredict_count = 0;
    integer forwarding_count = 0;
    integer branch_count = 0;
    integer writeback_count = 0;

    rv32i_pipeline dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificacion automatica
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

    // Monitor del procesador
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            cycles = cycles + 1;

            if (dut.stall_pc)
                stall_count = stall_count + 1;

            if (dut.mispredict)
                mispredict_count =
                    mispredict_count + 1;

            if (dut.id_ex_valid &&
                ((dut.forward_a != 0) ||
                 (dut.forward_b != 0)))
                forwarding_count =
                    forwarding_count + 1;

            if (dut.update_valid)
                branch_count = branch_count + 1;

            if (dut.wb_we) begin

                writeback_count =
                    writeback_count + 1;

                $display(
                    "CYCLE %0d: WB x%0d = %h",
                    cycles,
                    dut.wb_rd,
                    dut.wb_data
                );

            end

            $display(
                "PC=%h STALL=%b FLUSH=%b FA=%b FB=%b",
                dut.fetch_pc,
                dut.stall_pc,
                dut.flush_id_ex,
                dut.forward_a,
                dut.forward_b
            );

        end

    end

    initial begin

        $dumpfile("results/rv32i_pipeline.vcd");
        $dumpvars(0, tb_rv32i_pipeline);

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
            "programs/integration_test.hex",
            dut.if_unit.imem.memory,
            0,
            13
        );

        #2;

        // 1. Verificar PC inicial
        check(
            dut.fetch_pc == 0,
            "Reset PC"
        );

        // 2. Verificar pipeline vacio
        check(
            !dut.if_id_valid &&
            !dut.id_ex_valid &&
            !dut.ex_mem_valid &&
            !dut.mem_wb_valid,
            "Reset pipeline"
        );

        // Liberar reset
        @(negedge i_clk);

        i_rst_n = 1;

        // Ejecutar programa
        repeat (60) @(posedge i_clk);

        #1;

        // 3. Registro x0
        check(
            dut.id_unit.rf.registers[0] == 0,
            "x0 permanece en cero"
        );

        // 4. ADDI
        check(
            dut.id_unit.rf.registers[1] == 10,
            "x1 = 10"
        );

        // 5. ADDI
        check(
            dut.id_unit.rf.registers[2] == 20,
            "x2 = 20"
        );

        // 6. ADD
        check(
            dut.id_unit.rf.registers[3] == 30,
            "x3 = 30"
        );

        // 7. SUB
        check(
            dut.id_unit.rf.registers[4] == 20,
            "x4 = 20"
        );

        // 8. LW
        check(
            dut.id_unit.rf.registers[5] == 30,
            "x5 = 30"
        );

        // 9. Load-Use
        check(
            dut.id_unit.rf.registers[6] == 40,
            "x6 = 40"
        );

        // 10. Branch no tomado
        check(
            dut.id_unit.rf.registers[7] == 2,
            "x7 = 2"
        );

        // 11. JAL direccion de retorno
        check(
            dut.id_unit.rf.registers[8] == 44,
            "x8 = 44"
        );

        // 12. Destino JAL
        check(
            dut.id_unit.rf.registers[9] == 50,
            "x9 = 50"
        );

        // 13. Memoria de datos
        check(
            {
                dut.mem_unit.dmem.memory[3],
                dut.mem_unit.dmem.memory[2],
                dut.mem_unit.dmem.memory[1],
                dut.mem_unit.dmem.memory[0]
            } == 32'd30,
            "Memoria[0] = 30"
        );

        // 14. Load-Use Stall
        check(
            stall_count == 1,
            "Exactamente un Load-Use stall"
        );

        // 15. Forwarding
        check(
            forwarding_count > 0,
            "Forwarding utilizado"
        );

        // 16. Branch ejecutado
        check(
            branch_count == 1,
            "Branch condicional ejecutado"
        );

        // 17. Predicciones correctas
        check(
            mispredict_count == 0,
            "Sin predicciones incorrectas"
        );

        // 18. BHT actualizada
        check(
            dut.predictor.bht[7] == 2'b00,
            "BHT actualizada a Strongly Not Taken"
        );

        // 19. Cantidad de escrituras
        check(
            writeback_count == 10,
            "Cantidad correcta de escrituras WB"
        );

        // 20. PC en bucle final
        check(
            dut.fetch_pc == 52,
            "Programa llega al bucle final"
        );

        // Mostrar registros
        $display("");
        $display("REGISTER FILE:");

        for (int i = 0; i < 32; i++)
            $display(
                "x%0d = %h (%0d)",
                i,
                dut.id_unit.rf.registers[i],
                dut.id_unit.rf.registers[i]
            );

        // Mostrar estadisticas
        $display("");
        $display("------------------------------");
        $display("CYCLES: %0d", cycles);
        $display("STALLS: %0d", stall_count);
        $display("MISPREDICTIONS: %0d", mispredict_count);
        $display("FORWARDING CYCLES: %0d", forwarding_count);
        $display("BRANCHES: %0d", branch_count);
        $display("WRITEBACKS: %0d", writeback_count);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL PIPELINE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule