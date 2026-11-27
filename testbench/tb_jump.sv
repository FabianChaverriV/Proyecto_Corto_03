`timescale 1ns/1ps

module tb_jump;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer jal_count = 0;
    integer jalr_count = 0;
    integer mispredictions = 0;
    integer flushes = 0;
    integer stalls = 0;
    integer bht_updates = 0;
    integer jalr_forward_count = 0;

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

    // Monitor de saltos
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (dut.stall_pc)
                stalls = stalls + 1;

            if (dut.update_valid)
                bht_updates = bht_updates + 1;

            if (dut.mispredict)
                mispredictions =
                    mispredictions + 1;

            if (dut.flush_if_id &&
                dut.flush_id_ex)
                flushes = flushes + 1;

            if (dut.id_ex_valid) begin

                // Instruccion JAL
                if (dut.id_ex_jump == 2'b01) begin

                    jal_count = jal_count + 1;

                    if (dut.mispredict)
                        $fatal(
                            1,
                            "Unexpected JAL misprediction"
                        );

                end

                // Instruccion JALR
                if (dut.id_ex_jump == 2'b10) begin

                    jalr_count = jalr_count + 1;

                    $display(
                        "JALR PC=%0d TARGET=%0d",
                        dut.id_ex_pc,
                        dut.correct_pc
                    );

                    if (!dut.mispredict)
                        $fatal(
                            1,
                            "Expected JALR redirection"
                        );

                    // Retorno de subrutina
                    if (dut.id_ex_pc == 20) begin

                        if (dut.correct_pc !== 32'd4)
                            $fatal(
                                1,
                                "Incorrect return address"
                            );

                    end

                    // JALR con forwarding
                    if (dut.id_ex_pc == 12) begin

                        if (dut.correct_pc !== 32'd32)
                            $fatal(
                                1,
                                "Incorrect JALR target"
                            );

                        if (dut.forward_a !== 2'b10)
                            $fatal(
                                1,
                                "Missing JALR forwarding"
                            );

                        jalr_forward_count =
                            jalr_forward_count + 1;

                    end

                end

            end

            // Evitar escrituras incorrectas
            if (
                dut.wb_we &&
                (
                    dut.wb_rd == 5'd6 ||
                    dut.wb_rd == 5'd7
                )
            )
                $fatal(
                    1,
                    "Wrong-path instruction committed"
                );

        end

    end

    initial begin

        $dumpfile("results/jump.vcd");
        $dumpvars(0, tb_jump);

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
            "programs/jump_test.hex",
            dut.if_unit.imem.memory,
            0,
            9
        );

        #2;

        @(negedge i_clk);
        i_rst_n = 1;

        repeat (60) @(posedge i_clk);

        #1;

        // 1. Registro x0
        check(
            dut.id_unit.rf.registers[0] == 0,
            "x0 protegido"
        );

        // 2. Direccion de retorno JAL
        check(
            dut.id_unit.rf.registers[1] == 4,
            "JAL guarda PC mas 4"
        );

        // 3. Retorno correcto
        check(
            dut.id_unit.rf.registers[2] == 42,
            "Retorno correcto de subrutina"
        );

        // 4. Direccion impar
        check(
            dut.id_unit.rf.registers[3] == 33,
            "Direccion impar para JALR"
        );

        // 5. Subrutina ejecutada
        check(
            dut.id_unit.rf.registers[5] == 7,
            "Subrutina ejecutada correctamente"
        );

        // 6. Primera instruccion eliminada
        check(
            dut.id_unit.rf.registers[6] == 0,
            "Primera instruccion incorrecta eliminada"
        );

        // 7. Segunda instruccion eliminada
        check(
            dut.id_unit.rf.registers[7] == 0,
            "Segunda instruccion incorrecta eliminada"
        );

        // 8. Direccion de retorno JALR
        check(
            dut.id_unit.rf.registers[8] == 16,
            "JALR guarda PC mas 4"
        );

        // 9. Destino JALR
        check(
            dut.id_unit.rf.registers[9] == 50,
            "Destino correcto de JALR"
        );

        // 10. Cantidad de JALR
        check(
            jalr_count == 2,
            "Dos instrucciones JALR"
        );

        // 11. Instrucciones JAL
        check(
            jal_count > 1,
            "JAL inicial y bucle final"
        );

        // 12. Predicciones incorrectas
        check(
            mispredictions == 2,
            "Dos redirecciones JALR"
        );

        // 13. Flushes
        check(
            flushes == 2,
            "Dos correcciones del pipeline"
        );

        // 14. Forwarding JALR
        check(
            jalr_forward_count == 1,
            "Forwarding hacia JALR"
        );

        // 15. Sin stalls
        check(
            stalls == 0,
            "Sin stalls innecesarios"
        );

        // 16. Sin actualizaciones BHT
        check(
            bht_updates == 0,
            "JAL y JALR no actualizan BHT"
        );

        // 17 a 80. Verificar toda la BHT
        for (int i = 0; i < 64; i++) begin

            check(
                dut.predictor.bht[i] == 2'b01,
                $sformatf(
                    "BHT[%0d] permanece en 01",
                    i
                )
            );

        end

        // 81. Final del programa
        check(
            dut.fetch_pc == 36,
            "Programa llega al bucle final"
        );

        $display("------------------------------");
        $display("JAL COUNT: %0d", jal_count);
        $display("JALR COUNT: %0d", jalr_count);
        $display("MISPREDICTIONS: %0d", mispredictions);
        $display("FLUSHES: %0d", flushes);
        $display("STALLS: %0d", stalls);
        $display("BHT UPDATES: %0d", bht_updates);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL JUMP TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule