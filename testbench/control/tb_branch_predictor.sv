`timescale 1ns/1ps

module tb_branch_predictor;

    logic i_clk;
    logic i_rst_n;

    logic [31:0] i_fetch_pc;
    logic [31:0] i_update_pc;

    logic i_update_valid;
    logic i_actual_taken;

    logic o_predict_taken;

    integer tests = 0;

    branch_predictor dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_fetch_pc(i_fetch_pc),
        .i_update_pc(i_update_pc),
        .i_update_valid(i_update_valid),
        .i_actual_taken(i_actual_taken),
        .o_predict_taken(o_predict_taken)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Actualizar una entrada de la BHT
    task update(
        input logic [31:0] pc,
        input logic taken
    );

        @(negedge i_clk);

        i_update_pc = pc;
        i_actual_taken = taken;
        i_update_valid = 1;

        @(posedge i_clk);
        #1;

        i_update_valid = 0;

    endtask

    // Verificar prediccion y estado
    task check(
        input logic [31:0] pc,
        input logic [1:0] expected_state
    );

        i_fetch_pc = pc;

        #1;

        if (dut.bht[pc[7:2]] !== expected_state)

            $fatal(1,
                "FAIL: PC=%h estado esperado=%b obtenido=%b",
                pc,
                expected_state,
                dut.bht[pc[7:2]]);

        if (o_predict_taken !== expected_state[1])

            $fatal(1,
                "FAIL: PC=%h prediccion esperada=%b obtenida=%b",
                pc,
                expected_state[1],
                o_predict_taken);

        tests = tests + 1;

        $display(
            "PASS: test=%0d PC=%h estado=%b prediction=%b",
            tests,
            pc,
            expected_state,
            o_predict_taken);

    endtask

    initial begin

        $dumpfile("results/branch_predictor.vcd");
        $dumpvars(0, tb_branch_predictor);

        i_rst_n = 0;
        i_fetch_pc = 0;
        i_update_pc = 0;
        i_update_valid = 0;
        i_actual_taken = 0;

        #12;

        i_rst_n = 1;

        // Verificar inicializacion de las 64 entradas
        for (int i = 0; i < 64; i++) begin

            check(i * 4, 2'b01);

        end

        // Transicion 01 -> 10
        update(32'h00000000, 1);
        check(32'h00000000, 2'b10);

        // Transicion 10 -> 11
        update(32'h00000000, 1);
        check(32'h00000000, 2'b11);

        // Saturacion superior
        update(32'h00000000, 1);
        check(32'h00000000, 2'b11);

        // Transicion 11 -> 10
        update(32'h00000000, 0);
        check(32'h00000000, 2'b10);

        // Transicion 10 -> 01
        update(32'h00000000, 0);
        check(32'h00000000, 2'b01);

        // Transicion 01 -> 00
        update(32'h00000000, 0);
        check(32'h00000000, 2'b00);

        // Saturacion inferior
        update(32'h00000000, 0);
        check(32'h00000000, 2'b00);

        // Transicion 00 -> 01
        update(32'h00000000, 1);
        check(32'h00000000, 2'b01);

        // Entradas independientes
        update(32'h00000004, 1);
        check(32'h00000004, 2'b10);
        check(32'h00000000, 2'b01);
        check(32'h00000008, 2'b01);

        // Modificar otra entrada
        update(32'h00000008, 0);
        check(32'h00000008, 2'b00);
        check(32'h00000004, 2'b10);

        // Ultima entrada de la tabla
        update(32'h000000FC, 1);
        check(32'h000000FC, 2'b10);

        // Aliasing: PC diferentes con el mismo indice
        check(32'h00000104, 2'b10);

        update(32'h00000104, 1);
        check(32'h00000004, 2'b11);
        check(32'h00000104, 2'b11);

        // Actualizacion deshabilitada
        @(negedge i_clk);

        i_update_pc = 32'h00000004;
        i_actual_taken = 0;
        i_update_valid = 0;

        repeat (3) @(posedge i_clk);

        #1;

        check(32'h00000004, 2'b11);

        // Verificar escritura sincrona
        @(negedge i_clk);

        i_update_pc = 32'h00000000;
        i_actual_taken = 1;
        i_update_valid = 1;

        check(32'h00000000, 2'b01);

        @(posedge i_clk);
        #1;

        i_update_valid = 0;

        check(32'h00000000, 2'b10);

        // Lectura y actualizacion de entradas diferentes
        i_fetch_pc = 32'h00000004;

        update(32'h00000008, 1);

        check(32'h00000004, 2'b11);
        check(32'h00000008, 2'b01);

        // Reset asincrono
        @(negedge i_clk);

        i_rst_n = 0;

        #1;

        // Verificar reset de todas las entradas
        for (int i = 0; i < 64; i++) begin

            check(i * 4, 2'b01);

        end

        i_rst_n = 1;

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL BRANCH PREDICTOR TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
