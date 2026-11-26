`timescale 1ns/1ps

module tb_hazard_detection_unit;

    logic i_id_valid;
    logic i_id_uses_rs1;
    logic i_id_uses_rs2;

    logic [4:0] i_id_rs1;
    logic [4:0] i_id_rs2;

    logic i_ex_valid;
    logic i_ex_mem_read;
    logic [4:0] i_ex_rd;

    logic i_mispredict;

    logic o_stall_pc;
    logic o_stall_if_id;
    logic o_flush_if_id;
    logic o_flush_id_ex;
    logic o_redirect_pc;

    integer tests = 0;

    hazard_detection_unit dut (
        .i_id_valid(i_id_valid),
        .i_id_uses_rs1(i_id_uses_rs1),
        .i_id_uses_rs2(i_id_uses_rs2),
        .i_id_rs1(i_id_rs1),
        .i_id_rs2(i_id_rs2),
        .i_ex_valid(i_ex_valid),
        .i_ex_mem_read(i_ex_mem_read),
        .i_ex_rd(i_ex_rd),
        .i_mispredict(i_mispredict),
        .o_stall_pc(o_stall_pc),
        .o_stall_if_id(o_stall_if_id),
        .o_flush_if_id(o_flush_if_id),
        .o_flush_id_ex(o_flush_id_ex),
        .o_redirect_pc(o_redirect_pc)
    );

    // Restaurar condiciones iniciales
    task defaults;

        i_id_valid = 1;
        i_id_uses_rs1 = 1;
        i_id_uses_rs2 = 1;

        i_id_rs1 = 5'd1;
        i_id_rs2 = 5'd2;

        i_ex_valid = 1;
        i_ex_mem_read = 0;
        i_ex_rd = 5'd3;

        i_mispredict = 0;

    endtask

    // Verificacion automatica
    task check(
        input logic stall_pc,
        input logic stall_if_id,
        input logic flush_if_id,
        input logic flush_id_ex,
        input logic redirect_pc
    );

        #10;

        if ({
            o_stall_pc,
            o_stall_if_id,
            o_flush_if_id,
            o_flush_id_ex,
            o_redirect_pc
        } !== {
            stall_pc,
            stall_if_id,
            flush_if_id,
            flush_id_ex,
            redirect_pc
        })

            $fatal(1,
                "FAIL: test=%0d esperado=%b obtenido=%b",
                tests + 1,
                {
                    stall_pc,
                    stall_if_id,
                    flush_if_id,
                    flush_id_ex,
                    redirect_pc
                },
                {
                    o_stall_pc,
                    o_stall_if_id,
                    o_flush_if_id,
                    o_flush_id_ex,
                    o_redirect_pc
                });

        tests = tests + 1;

        $display(
            "PASS: test=%0d stall_pc=%b stall_if_id=%b flush_if_id=%b flush_id_ex=%b redirect=%b",
            tests,
            o_stall_pc,
            o_stall_if_id,
            o_flush_if_id,
            o_flush_id_ex,
            o_redirect_pc
        );

    endtask

    initial begin

        $dumpfile("results/hazard_detection_unit.vcd");
        $dumpvars(0, tb_hazard_detection_unit);

        // 1. Funcionamiento normal
        defaults();
        check(0,0,0,0,0);

        // 2. Dependencia ALU: forwarding suficiente
        defaults();
        i_ex_rd = 5'd1;
        check(0,0,0,0,0);

        // 3. Load sin dependencias
        defaults();
        i_ex_mem_read = 1;
        check(0,0,0,0,0);

        // 4. Load-Use en rs1
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        check(1,1,0,1,0);

        // 5. Load-Use en rs2
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd2;
        check(1,1,0,1,0);

        // 6. Dependencia en ambos operandos
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_rs2 = 5'd1;
        check(1,1,0,1,0);

        // 7. ID no utiliza rs1
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_uses_rs1 = 0;
        check(0,0,0,0,0);

        // 8. ID no utiliza rs2
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd2;
        i_id_uses_rs2 = 0;
        check(0,0,0,0,0);

        // 9. ID no utiliza ningun operando
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_rs2 = 5'd1;
        i_id_uses_rs1 = 0;
        i_id_uses_rs2 = 0;
        check(0,0,0,0,0);

        // 10. Load con destino x0
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd0;
        i_id_rs1 = 5'd0;
        i_id_rs2 = 5'd0;
        check(0,0,0,0,0);

        // 11. Instruccion ID invalida
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_valid = 0;
        check(0,0,0,0,0);

        // 12. Instruccion EX invalida
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_ex_valid = 0;
        check(0,0,0,0,0);

        // 13. Prediccion incorrecta
        defaults();
        i_mispredict = 1;
        check(0,0,1,1,1);

        // 14. Mispredict tiene prioridad sobre stall
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_mispredict = 1;
        check(0,0,1,1,1);

        // 15. Prioridad con dependencia en rs2
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd2;
        i_mispredict = 1;
        check(0,0,1,1,1);

        // 16. Recuperacion despues de un flush
        defaults();
        check(0,0,0,0,0);

        // 17. Detectar dependencia
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        check(1,1,0,1,0);

        // 18. Liberar stall cuando EX queda invalido
        i_ex_valid = 0;
        check(0,0,0,0,0);

        // 19. rs1 no utilizado, rs2 dependiente
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_rs2 = 5'd1;
        i_id_uses_rs1 = 0;
        check(1,1,0,1,0);

        // 20. rs2 no utilizado, rs1 dependiente
        defaults();
        i_ex_mem_read = 1;
        i_ex_rd = 5'd1;
        i_id_rs2 = 5'd1;
        i_id_uses_rs2 = 0;
        check(1,1,0,1,0);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL HAZARD DETECTION TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
