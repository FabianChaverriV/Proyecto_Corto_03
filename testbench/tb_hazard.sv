`timescale 1ns/1ps

module tb_hazard;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer stalls = 0;
    integer alu_stalls = 0;
    integer store_stalls = 0;
    integer branch_stalls = 0;
    integer mispredictions = 0;

    logic previous_stall = 0;

    logic [31:0] previous_pc;
    logic [31:0] previous_instr;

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

    // Monitor de riesgos
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (previous_stall) begin

                // El PC debe permanecer detenido
                if (dut.fetch_pc !== previous_pc)
                    $fatal(
                        1,
                        "PC changed during stall"
                    );

                // IF/ID debe conservar la instruccion
                if (dut.if_id_instr !== previous_instr)
                    $fatal(
                        1,
                        "IF/ID changed during stall"
                    );

                // ID/EX debe contener una burbuja
                if (dut.id_ex_valid !== 1'b0)
                    $fatal(
                        1,
                        "Bubble was not inserted"
                    );

                // El stall debe durar un ciclo
                if (dut.stall_pc !== 1'b0)
                    $fatal(
                        1,
                        "Unexpected consecutive stall"
                    );

            end

            if (dut.stall_pc) begin

                stalls = stalls + 1;

                if (!dut.stall_if_id ||
                    !dut.flush_id_ex ||
                    dut.flush_if_id ||
                    dut.redirect_pc)
                    $fatal(
                        1,
                        "Incorrect hazard control signals"
                    );

                case (dut.if_id_pc)

                    32'd12:
                        alu_stalls = alu_stalls + 1;

                    32'd20:
                        store_stalls = store_stalls + 1;

                    32'd56:
                        branch_stalls = branch_stalls + 1;

                    default:
                        $fatal(
                            1,
                            "Unexpected stall at PC=%0d",
                            dut.if_id_pc
                        );

                endcase

                $display(
                    "STALL: EX_PC=%0d ID_PC=%0d RD=%0d",
                    dut.id_ex_pc,
                    dut.if_id_pc,
                    dut.id_ex_rd
                );

            end

            if (dut.mispredict) begin

                mispredictions =
                    mispredictions + 1;

                if (!dut.flush_if_id ||
                    !dut.flush_id_ex ||
                    !dut.redirect_pc)
                    $fatal(
                        1,
                        "Incorrect branch recovery"
                    );

                $display(
                    "MISPREDICT: PC=%0d TARGET=%0d",
                    dut.id_ex_pc,
                    dut.correct_pc
                );

            end

            // Instruccion de trayectoria incorrecta
            if (dut.wb_we && dut.wb_rd == 11)
                $fatal(
                    1,
                    "Wrong-path instruction committed"
                );

            previous_stall = dut.stall_pc;
            previous_pc = dut.fetch_pc;
            previous_instr = dut.if_id_instr;

        end else begin

            previous_stall = 0;

        end

    end

    initial begin

        $dumpfile("results/hazard.vcd");
        $dumpvars(0, tb_hazard);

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
            "programs/hazard_test.hex",
            dut.if_unit.imem.memory,
            0,
            17
        );

        #2;

        @(negedge i_clk);
        i_rst_n = 1;

        repeat (80) @(posedge i_clk);

        #1;

        // 1 a 13. Verificar registros

        check(
            dut.id_unit.rf.registers[0] == 0,
            "x0 protegido"
        );

        check(
            dut.id_unit.rf.registers[1] == 10,
            "x1 = 10"
        );

        check(
            dut.id_unit.rf.registers[2] == 10,
            "x2 Load correcto"
        );

        check(
            dut.id_unit.rf.registers[3] == 20,
            "x3 Load-Use ALU correcto"
        );

        check(
            dut.id_unit.rf.registers[4] == 10,
            "x4 Load para Store"
        );

        check(
            dut.id_unit.rf.registers[5] == 10,
            "x5 lectura de Store"
        );

        check(
            dut.id_unit.rf.registers[6] == 1,
            "x6 instruccion independiente"
        );

        check(
            dut.id_unit.rf.registers[7] == 20,
            "x7 dependencia sin stall"
        );

        check(
            dut.id_unit.rf.registers[8] == 10,
            "x8 sin dependencia falsa de x0"
        );

        check(
            dut.id_unit.rf.registers[9] == 9,
            "x9 escritura sin dependencia RAW"
        );

        check(
            dut.id_unit.rf.registers[10] == 10,
            "x10 Load para Branch"
        );

        check(
            dut.id_unit.rf.registers[11] == 0,
            "x11 trayectoria incorrecta eliminada"
        );

        check(
            dut.id_unit.rf.registers[12] == 42,
            "x12 destino correcto del Branch"
        );

        // 14. Primera palabra de memoria
        check(
            {
                dut.mem_unit.dmem.memory[3],
                dut.mem_unit.dmem.memory[2],
                dut.mem_unit.dmem.memory[1],
                dut.mem_unit.dmem.memory[0]
            } == 32'd10,
            "Memoria[0] = 10"
        );

        // 15. Segunda palabra de memoria
        check(
            {
                dut.mem_unit.dmem.memory[7],
                dut.mem_unit.dmem.memory[6],
                dut.mem_unit.dmem.memory[5],
                dut.mem_unit.dmem.memory[4]
            } == 32'd10,
            "Memoria[4] = 10"
        );

        // 16. Cantidad total de stalls
        check(
            stalls == 3,
            "Exactamente tres stalls"
        );

        // 17. Load-Use ALU
        check(
            alu_stalls == 1,
            "Un stall Load-ALU"
        );

        // 18. Load-Use Store
        check(
            store_stalls == 1,
            "Un stall Load-Store"
        );

        // 19. Load-Use Branch
        check(
            branch_stalls == 1,
            "Un stall Load-Branch"
        );

        // 20. Prediccion incorrecta
        check(
            mispredictions == 1,
            "Una prediccion incorrecta"
        );

        // 21. Actualizacion BHT
        check(
            dut.predictor.bht[14] == 2'b10,
            "BHT actualizada correctamente"
        );

        // 22. Final del programa
        check(
            dut.fetch_pc == 68,
            "Programa llega al bucle final"
        );

        $display("------------------------------");
        $display("TOTAL STALLS: %0d", stalls);
        $display("ALU STALLS: %0d", alu_stalls);
        $display("STORE STALLS: %0d", store_stalls);
        $display("BRANCH STALLS: %0d", branch_stalls);
        $display("MISPREDICTIONS: %0d", mispredictions);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL HAZARD TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule