`timescale 1ns/1ps

module tb_branch_prediction;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer branches = 0;
    integer mispredictions = 0;
    integer taken = 0;
    integer not_taken = 0;
    integer flushes = 0;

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

    // Monitor de branches
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (dut.update_valid) begin

                branches = branches + 1;

                if (dut.actual_taken)
                    taken = taken + 1;
                else
                    not_taken = not_taken + 1;

                $display(
                    "BRANCH PC=%0d PRED=%b ACTUAL=%b BHT=%b",
                    dut.update_pc,
                    dut.id_ex_predicted_taken,
                    dut.actual_taken,
                    dut.predictor.bht[
                        dut.update_pc[7:2]
                    ]
                );

            end

            if (dut.mispredict) begin

                mispredictions =
                    mispredictions + 1;

                $display(
                    "MISPREDICT: PC=%0d CORRECT_PC=%0d",
                    dut.id_ex_pc,
                    dut.correct_pc
                );

            end

            if (dut.flush_if_id &&
                dut.flush_id_ex)
                flushes = flushes + 1;

            // x4 pertenece a la trayectoria incorrecta
            if (dut.wb_we && dut.wb_rd == 5'd4)
                $fatal(
                    1,
                    "Wrong-path instruction reached WB"
                );

        end

    end

    initial begin

        $dumpfile("results/branch_prediction.vcd");
        $dumpvars(0, tb_branch_prediction);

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
            "programs/branch_prediction_test.hex",
            dut.if_unit.imem.memory,
            0,
            8
        );

        #2;

        // 1. Estado inicial del predictor
        check(
            dut.predictor.bht[3] == 2'b01,
            "BHT estado inicial"
        );

        @(negedge i_clk);
        i_rst_n = 1;

        repeat (80) @(posedge i_clk);

        #1;

        // 2
        check(
            dut.id_unit.rf.registers[1] == 5,
            "x1 limite del bucle"
        );

        // 3
        check(
            dut.id_unit.rf.registers[2] == 5,
            "x2 contador final"
        );

        // 4
        check(
            dut.id_unit.rf.registers[3] == 99,
            "Salida correcta del bucle"
        );

        // 5
        check(
            dut.id_unit.rf.registers[4] == 0,
            "Wrong-path instruction eliminada"
        );

        // 6
        check(
            dut.id_unit.rf.registers[5] == 42,
            "Destino correcto del branch"
        );

        // 7
        check(
            branches == 6,
            "Seis branches ejecutados"
        );

        // 8
        check(
            taken == 5,
            "Cinco branches tomados"
        );

        // 9
        check(
            not_taken == 1,
            "Un branch no tomado"
        );

        // 10
        check(
            mispredictions == 3,
            "Tres predicciones incorrectas"
        );

        // 11
        check(
            flushes == 3,
            "Tres correcciones del pipeline"
        );

        // 12
        check(
            dut.predictor.bht[3] == 2'b10,
            "BHT aprendizaje del bucle"
        );

        // 13
        check(
            dut.predictor.bht[5] == 2'b10,
            "BHT segundo branch"
        );

        // 14
        check(
            dut.fetch_pc == 32,
            "Programa alcanza bucle final"
        );

        // 15
        check(
            dut.id_unit.rf.registers[0] == 0,
            "Registro x0 protegido"
        );

        $display("------------------------------");
        $display("BRANCHES: %0d", branches);
        $display("TAKEN: %0d", taken);
        $display("NOT TAKEN: %0d", not_taken);
        $display("MISPREDICTIONS: %0d", mispredictions);
        $display("FLUSHES: %0d", flushes);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL BRANCH PREDICTION TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule