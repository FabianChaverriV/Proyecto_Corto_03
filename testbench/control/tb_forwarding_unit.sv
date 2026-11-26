`timescale 1ns/1ps

module tb_forwarding_unit;

    logic [4:0] i_rs1;
    logic [4:0] i_rs2;
    logic [4:0] i_ex_rd;
    logic [4:0] i_wb_rd;

    logic i_valid;
    logic i_uses_rs1;
    logic i_uses_rs2;

    logic i_ex_valid;
    logic i_ex_reg_write;
    logic i_ex_mem_read;

    logic i_wb_valid;
    logic i_wb_reg_write;

    logic [1:0] o_forward_a;
    logic [1:0] o_forward_b;

    integer tests = 0;

    forwarding_unit dut (
        .i_rs1(i_rs1),
        .i_rs2(i_rs2),
        .i_ex_rd(i_ex_rd),
        .i_wb_rd(i_wb_rd),
        .i_valid(i_valid),
        .i_uses_rs1(i_uses_rs1),
        .i_uses_rs2(i_uses_rs2),
        .i_ex_valid(i_ex_valid),
        .i_ex_reg_write(i_ex_reg_write),
        .i_ex_mem_read(i_ex_mem_read),
        .i_wb_valid(i_wb_valid),
        .i_wb_reg_write(i_wb_reg_write),
        .o_forward_a(o_forward_a),
        .o_forward_b(o_forward_b)
    );

    // Restaurar condiciones iniciales
    task defaults;

        i_rs1 = 5'd1;
        i_rs2 = 5'd2;

        i_ex_rd = 5'd3;
        i_wb_rd = 5'd4;

        i_valid = 1;
        i_uses_rs1 = 1;
        i_uses_rs2 = 1;

        i_ex_valid = 1;
        i_ex_reg_write = 1;
        i_ex_mem_read = 0;

        i_wb_valid = 1;
        i_wb_reg_write = 1;

    endtask

    // Verificacion automatica
    task check(
        input logic [1:0] expected_a,
        input logic [1:0] expected_b
    );

        #10;

        if (o_forward_a !== expected_a ||
            o_forward_b !== expected_b)

            $fatal(1,
                "FAIL: test=%0d esperado=%b,%b obtenido=%b,%b",
                tests + 1,
                expected_a, expected_b,
                o_forward_a, o_forward_b);

        tests = tests + 1;

        $display(
            "PASS: test=%0d ForwardA=%b ForwardB=%b",
            tests, o_forward_a, o_forward_b);

    endtask

    initial begin

        $dumpfile("results/forwarding_unit.vcd");
        $dumpvars(0, tb_forwarding_unit);

        // 1. Sin dependencias
        defaults();
        check(2'b00, 2'b00);

        // 2. EX/MEM hacia A
        defaults();
        i_ex_rd = 5'd1;
        check(2'b10, 2'b00);

        // 3. EX/MEM hacia B
        defaults();
        i_ex_rd = 5'd2;
        check(2'b00, 2'b10);

        // 4. MEM/WB hacia A
        defaults();
        i_wb_rd = 5'd1;
        check(2'b01, 2'b00);

        // 5. MEM/WB hacia B
        defaults();
        i_wb_rd = 5'd2;
        check(2'b00, 2'b01);

        // 6. EX/MEM hacia A y MEM/WB hacia B
        defaults();
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd2;
        check(2'b10, 2'b01);

        // 7. MEM/WB hacia A y EX/MEM hacia B
        defaults();
        i_ex_rd = 5'd2;
        i_wb_rd = 5'd1;
        check(2'b01, 2'b10);

        // 8. EX/MEM hacia ambos operandos
        defaults();
        i_rs2 = 5'd1;
        i_ex_rd = 5'd1;
        check(2'b10, 2'b10);

        // 9. MEM/WB hacia ambos operandos
        defaults();
        i_rs2 = 5'd1;
        i_wb_rd = 5'd1;
        check(2'b01, 2'b01);

        // 10. Prioridad EX/MEM sobre MEM/WB
        defaults();
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd1;
        check(2'b10, 2'b00);

        // 11. Prioridad en operando B
        defaults();
        i_ex_rd = 5'd2;
        i_wb_rd = 5'd2;
        check(2'b00, 2'b10);

        // 12. EX/MEM invalido
        defaults();
        i_ex_rd = 5'd1;
        i_ex_valid = 0;
        check(2'b00, 2'b00);

        // 13. MEM/WB invalido
        defaults();
        i_wb_rd = 5'd2;
        i_wb_valid = 0;
        check(2'b00, 2'b00);

        // 14. EX/MEM no escribe registros
        defaults();
        i_ex_rd = 5'd1;
        i_ex_reg_write = 0;
        check(2'b00, 2'b00);

        // 15. MEM/WB no escribe registros
        defaults();
        i_wb_rd = 5'd2;
        i_wb_reg_write = 0;
        check(2'b00, 2'b00);

        // 16. Proteccion de x0
        defaults();
        i_rs1 = 5'd0;
        i_rs2 = 5'd0;
        i_ex_rd = 5'd0;
        i_wb_rd = 5'd0;
        check(2'b00, 2'b00);

        // 17. Instruccion no utiliza rs1
        defaults();
        i_ex_rd = 5'd1;
        i_uses_rs1 = 0;
        check(2'b00, 2'b00);

        // 18. Instruccion no utiliza rs2
        defaults();
        i_wb_rd = 5'd2;
        i_uses_rs2 = 0;
        check(2'b00, 2'b00);

        // 19. Instruccion actual invalida
        defaults();
        i_valid = 0;
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd2;
        check(2'b00, 2'b00);

        // 20. Load pendiente en EX/MEM hacia A
        defaults();
        i_ex_rd = 5'd1;
        i_ex_mem_read = 1;
        check(2'b00, 2'b00);

        // 21. Load bloquea valor antiguo de MEM/WB
        defaults();
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd1;
        i_ex_mem_read = 1;
        check(2'b00, 2'b00);

        // 22. Load pendiente hacia B
        defaults();
        i_ex_rd = 5'd2;
        i_wb_rd = 5'd2;
        i_ex_mem_read = 1;
        check(2'b00, 2'b00);

        // 23. EX/MEM invalido permite MEM/WB
        defaults();
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd1;
        i_ex_valid = 0;
        check(2'b01, 2'b00);

        // 24. EX/MEM sin escritura permite MEM/WB
        defaults();
        i_ex_rd = 5'd2;
        i_wb_rd = 5'd2;
        i_ex_reg_write = 0;
        check(2'b00, 2'b01);

        // 25. Load pendiente no bloquea otro registro
        defaults();
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd2;
        i_ex_mem_read = 1;
        check(2'b00, 2'b01);

        // 26. Load pendiente hacia ambos operandos
        defaults();
        i_rs2 = 5'd1;
        i_ex_rd = 5'd1;
        i_wb_rd = 5'd1;
        i_ex_mem_read = 1;
        check(2'b00, 2'b00);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL FORWARDING UNIT TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
