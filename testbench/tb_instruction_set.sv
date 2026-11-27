`timescale 1ns/1ps

module tb_instruction_set;

    logic i_clk;
    logic i_rst_n;

    integer tests = 0;
    integer stalls = 0;
    integer mispredictions = 0;
    integer branches = 0;
    integer taken = 0;
    integer loads = 0;
    integer stores = 0;
    integer jalr_count = 0;
    integer auipc_count = 0;
    integer illegal_count = 0;
    integer writebacks = 0;

    logic [7:0] branch_seen = 0;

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

    // Verificar registros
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

    // Leer palabra de memoria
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

    // Monitor del procesador
    always @(posedge i_clk) begin

        if (i_rst_n) begin

            if (dut.stall_pc)
                stalls = stalls + 1;

            if (dut.mispredict)
                mispredictions =
                    mispredictions + 1;

            // Monitor de branches
            if (dut.update_valid) begin

                branches = branches + 1;

                branch_seen[dut.id_ex_funct3] =
                    1'b1;

                if (dut.actual_taken)
                    taken = taken + 1;

                if (dut.actual_taken !== 1'b1)
                    $fatal(
                        1,
                        "Branch should be taken"
                    );

                if (
                    dut.correct_pc !==
                    (dut.id_ex_pc + 32'd8)
                )
                    $fatal(
                        1,
                        "Incorrect branch target"
                    );

                $display(
                    "BRANCH: PC=%0d FUNCT3=%b",
                    dut.id_ex_pc,
                    dut.id_ex_funct3
                );

            end

            // Monitor de memoria
            if (dut.ex_mem_valid) begin

                if (dut.ex_mem_mem_read)
                    loads = loads + 1;

                if (dut.ex_mem_mem_write)
                    stores = stores + 1;

            end

            // Monitor de JALR
            if (
                dut.id_ex_valid &&
                dut.id_ex_jump == 2'b10
            ) begin

                jalr_count = jalr_count + 1;

                if (dut.correct_pc !== 32'd192)
                    $fatal(
                        1,
                        "Incorrect JALR target"
                    );

            end

            // Monitor de instruccion ilegal
            if (
                dut.if_id_valid &&
                dut.if_id_instr == 32'hFFFFFFFF
            ) begin

                illegal_count =
                    illegal_count + 1;

                if (dut.id_valid !== 1'b0)
                    $fatal(
                        1,
                        "Illegal instruction accepted"
                    );

            end

            // Monitor de Write Back
            if (dut.wb_we) begin

                writebacks = writebacks + 1;

                if (
                    dut.wb_rd == 5'd29 &&
                    dut.wb_data == 32'd168
                )
                    auipc_count =
                        auipc_count + 1;

                if (dut.wb_rd == 5'd31)
                    $fatal(
                        1,
                        "Wrong-path instruction committed"
                    );

                if (dut.wb_rd == 5'd0)
                    $fatal(
                        1,
                        "Unexpected write to x0"
                    );

                $display(
                    "WB: x%0d = %h",
                    dut.wb_rd,
                    dut.wb_data
                );

            end

        end

    end

    initial begin

        $dumpfile("results/instruction_set.vcd");
        $dumpvars(0, tb_instruction_set);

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
            "programs/instruction_set_test.hex",
            dut.if_unit.imem.memory,
            0,
            49
        );

        #2;

        @(negedge i_clk);
        i_rst_n = 1;

        // Ejecutar programa completo
        repeat (150) @(posedge i_clk);

        #1;

        // =====================================
        // VERIFICACION DEL REGISTER FILE
        // =====================================

        check_reg(0,  32'h00000000);
        check_reg(1,  32'hFFFFFFF8);
        check_reg(2,  32'h00000003);

        // Instrucciones tipo R
        check_reg(3,  32'hFFFFFFFB);
        check_reg(4,  32'hFFFFFFF5);
        check_reg(5,  32'hFFFFFFC0);
        check_reg(6,  32'h00000001);
        check_reg(7,  32'h00000000);
        check_reg(8,  32'hFFFFFFFB);
        check_reg(9,  32'h1FFFFFFF);
        check_reg(10, 32'hFFFFFFFF);
        check_reg(11, 32'hFFFFFFFB);
        check_reg(12, 32'h00000000);

        // Instrucciones tipo I
        check_reg(13, 32'hFFFFFFFD);
        check_reg(14, 32'h00000001);
        check_reg(15, 32'h00000000);
        check_reg(16, 32'hFFFFFFFB);
        check_reg(17, 32'hFFFFFFFB);
        check_reg(18, 32'h00000000);
        check_reg(19, 32'hFFFFFFC0);
        check_reg(20, 32'h1FFFFFFF);
        check_reg(21, 32'hFFFFFFFF);

        // Loads
        check_reg(22, 32'hFFFFFFF8);
        check_reg(23, 32'h000000F8);
        check_reg(24, 32'hFFFFFFF8);
        check_reg(25, 32'h0000FFF8);
        check_reg(26, 32'hFFFFFFF8);

        // JAL y JALR
        check_reg(27, 32'd176);
        check_reg(28, 32'd188);

        // ADDI posterior a AUIPC
        check_reg(29, 32'd193);

        // LUI
        check_reg(30, 32'h12345000);

        // Wrong-path instructions
        check_reg(31, 32'h00000000);

        // =====================================
        // VERIFICACION DE MEMORIA
        // =====================================

        // 33. SW
        check(
            read_word(0) == 32'hFFFFFFF8,
            "SW correcto"
        );

        // 34. SB
        check(
            dut.mem_unit.dmem.memory[4] == 8'hF8,
            "SB correcto"
        );

        // 35. Byte no modificado
        check(
            dut.mem_unit.dmem.memory[5] == 8'h00,
            "Byte adyacente protegido"
        );

        // 36. SH
        check(
            {
                dut.mem_unit.dmem.memory[7],
                dut.mem_unit.dmem.memory[6]
            } == 16'hFFF8,
            "SH correcto"
        );

        // =====================================
        // VERIFICACION DE CONTROL
        // =====================================

        // 37
        check(
            branches == 6,
            "Seis branches ejecutados"
        );

        // 38
        check(
            taken == 6,
            "Todos los branches tomados"
        );

        // 39
        check(
            branch_seen == 8'b11110011,
            "Seis tipos de branch verificados"
        );

        // 40
        check(
            loads == 5,
            "Cinco tipos de Load"
        );

        // 41
        check(
            stores == 3,
            "Tres tipos de Store"
        );

        // 42
        check(
            jalr_count == 1,
            "JALR ejecutado"
        );

        // 43
        check(
            auipc_count == 1,
            "AUIPC escribe resultado correcto"
        );

        // 44
        check(
            illegal_count == 1,
            "Instruccion ilegal descartada"
        );

        // 45
        check(
            stalls == 0,
            "Sin stalls innecesarios"
        );

        // 46
        check(
            mispredictions == 7,
            "Seis branches y un JALR corregidos"
        );

        // 47
        check(
            dut.fetch_pc == 32'd196,
            "Programa alcanza bucle final"
        );

        // 48
        check(
            writebacks == 31,
            "Cantidad correcta de escrituras"
        );

        // =====================================
        // VERIFICACION DEL PREDICTOR
        // =====================================

        // 49 a 54
        for (int i = 29; i <= 39; i = i + 2) begin

            check(
                dut.predictor.bht[i] == 2'b10,
                $sformatf(
                    "BHT[%0d] actualizada",
                    i
                )
            );

        end

        // Mostrar banco de registros
        $display("");
        $display("FINAL REGISTER FILE:");

        for (int i = 0; i < 32; i++)
            $display(
                "x%0d = %h",
                i,
                dut.id_unit.rf.registers[i]
            );

        // Resultados finales
        $display("");
        $display("------------------------------");
        $display("BRANCHES: %0d", branches);
        $display("TAKEN: %0d", taken);
        $display("LOADS: %0d", loads);
        $display("STORES: %0d", stores);
        $display("STALLS: %0d", stalls);
        $display("MISPREDICTIONS: %0d", mispredictions);
        $display("WRITEBACKS: %0d", writebacks);
        $display("ILLEGAL INSTRUCTIONS: %0d", illegal_count);
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL INSTRUCTION SET TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule