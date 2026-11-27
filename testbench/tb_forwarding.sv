`timescale 1ns/1ps

module tb_forwarding;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;

    integer ex_a_count = 0;
    integer ex_b_count = 0;

    integer wb_a_count = 0;
    integer wb_b_count = 0;

    integer simultaneous_count = 0;
    integer priority_count = 0;
    integer store_forward_count = 0;
    integer auipc_forward_count = 0;

    integer stalls = 0;
    integer mispredictions = 0;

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

    // Monitor del forwarding
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (dut.stall_pc)
                stalls = stalls + 1;

            if (dut.mispredict)
                mispredictions =
                    mispredictions + 1;

            if (dut.id_ex_valid) begin

                if (dut.forward_a == 2'b10)
                    ex_a_count = ex_a_count + 1;

                if (dut.forward_b == 2'b10)
                    ex_b_count = ex_b_count + 1;

                if (dut.forward_a == 2'b01)
                    wb_a_count = wb_a_count + 1;

                if (dut.forward_b == 2'b01)
                    wb_b_count = wb_b_count + 1;

                // Forwarding desde dos etapas
                if (
                    (dut.forward_a == 2'b01 &&
                     dut.forward_b == 2'b10) ||

                    (dut.forward_a == 2'b10 &&
                     dut.forward_b == 2'b01)
                )
                    simultaneous_count =
                        simultaneous_count + 1;

                // Prioridad EX/MEM sobre MEM/WB
                if (
                    dut.id_ex_pc == 28 &&
                    dut.ex_mem_valid &&
                    dut.mem_wb_valid &&
                    dut.ex_mem_reg_write &&
                    dut.mem_wb_reg_write &&
                    dut.ex_mem_rd == 6 &&
                    dut.mem_wb_rd == 6
                ) begin

                    if (dut.forward_a !== 2'b10)
                        $fatal(
                            1,
                            "Incorrect forwarding priority"
                        );

                    priority_count =
                        priority_count + 1;

                end

                // Forwarding hacia Store
                if (
                    dut.id_ex_mem_write &&
                    dut.forward_b == 2'b10
                )
                    store_forward_count =
                        store_forward_count + 1;

                // Forwarding de AUIPC
                if (
                    dut.id_ex_pc == 40 &&
                    dut.forward_a == 2'b10 &&
                    dut.ex_mem_result_src == 2'b11
                )
                    auipc_forward_count =
                        auipc_forward_count + 1;

                // x0 nunca debe recibir forwarding
                if (
                    dut.id_ex_uses_rs1 &&
                    dut.id_ex_rs1 == 0 &&
                    dut.forward_a !== 2'b00
                )
                    $fatal(1, "Forwarding A to x0");

                if (
                    dut.id_ex_uses_rs2 &&
                    dut.id_ex_rs2 == 0 &&
                    dut.forward_b !== 2'b00
                )
                    $fatal(1, "Forwarding B to x0");

                $display(
                    "EX PC=%0d FA=%b FB=%b",
                    dut.id_ex_pc,
                    dut.forward_a,
                    dut.forward_b
                );

            end

        end

    end

    initial begin

        $dumpfile("results/forwarding.vcd");
        $dumpvars(0, tb_forwarding);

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
            "programs/forwarding_test.hex",
            dut.if_unit.imem.memory,
            0,
            13
        );

        #2;

        @(negedge i_clk);
        i_rst_n = 1;

        repeat (60) @(posedge i_clk);

        #1;

        // 1 a 11. Verificar registros

        check(
            dut.id_unit.rf.registers[0] == 0,
            "x0 protegido"
        );

        check(
            dut.id_unit.rf.registers[1] == 10,
            "x1 = 10"
        );

        check(
            dut.id_unit.rf.registers[2] == 20,
            "x2 = 20"
        );

        check(
            dut.id_unit.rf.registers[3] == 30,
            "x3 = 30"
        );

        check(
            dut.id_unit.rf.registers[4] == 60,
            "x4 = 60"
        );

        check(
            dut.id_unit.rf.registers[5] == 70,
            "x5 = 70"
        );

        check(
            dut.id_unit.rf.registers[6] == 7,
            "x6 resultado mas reciente"
        );

        check(
            dut.id_unit.rf.registers[7] == 17,
            "x7 prioridad correcta"
        );

        check(
            dut.id_unit.rf.registers[8] == 4132,
            "x8 AUIPC"
        );

        check(
            dut.id_unit.rf.registers[9] == 4142,
            "x9 forwarding AUIPC"
        );

        check(
            dut.id_unit.rf.registers[10] == 10,
            "x10 sin forwarding de x0"
        );

        // 12. Store con forwarding
        check(
            {
                dut.mem_unit.dmem.memory[3],
                dut.mem_unit.dmem.memory[2],
                dut.mem_unit.dmem.memory[1],
                dut.mem_unit.dmem.memory[0]
            } == 32'd17,
            "Store con dato actualizado"
        );

        // 13. Forwarding EX/MEM A
        check(
            ex_a_count > 0,
            "Forwarding EX/MEM operando A"
        );

        // 14. Forwarding EX/MEM B
        check(
            ex_b_count > 0,
            "Forwarding EX/MEM operando B"
        );

        // 15. Forwarding MEM/WB A
        check(
            wb_a_count > 0,
            "Forwarding MEM/WB operando A"
        );

        // 16. Forwarding simultaneo
        check(
            simultaneous_count > 0,
            "Forwarding desde ambas etapas"
        );

        // 17. Prioridad
        check(
            priority_count == 1,
            "Prioridad EX/MEM sobre MEM/WB"
        );

        // 18. Forwarding Store
        check(
            store_forward_count == 1,
            "Forwarding hacia Store"
        );

        // 19. Forwarding AUIPC
        check(
            auipc_forward_count == 1,
            "Forwarding resultado AUIPC"
        );

        // 20. Sin stalls
        check(
            stalls == 0,
            "Sin stalls innecesarios"
        );

        // 21. Sin predicciones incorrectas
        check(
            mispredictions == 0,
            "Sin predicciones incorrectas"
        );

        // 22. Final del programa
        check(
            dut.fetch_pc == 52,
            "Programa llega al bucle final"
        );

        $display("------------------------------");

        $display(
            "EX/MEM FORWARD A: %0d",
            ex_a_count
        );

        $display(
            "EX/MEM FORWARD B: %0d",
            ex_b_count
        );

        $display(
            "MEM/WB FORWARD A: %0d",
            wb_a_count
        );

        $display(
            "MEM/WB FORWARD B: %0d",
            wb_b_count
        );

        $display(
            "SIMULTANEOUS: %0d",
            simultaneous_count
        );

        $display(
            "PRIORITY: %0d",
            priority_count
        );

        $display(
            "STORE FORWARD: %0d",
            store_forward_count
        );

        $display(
            "AUIPC FORWARD: %0d",
            auipc_forward_count
        );

        $display("STALLS: %0d", stalls);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL FORWARDING TESTS PASSED");

        $display("------------------------------");

        $finish;

    end

endmodule