`timescale 1ns/1ps

module tb_if_stage;

    logic i_clk;
    logic i_rst_n;

    logic i_stall_pc;
    logic i_stall_if_id;
    logic i_flush_if_id;

    logic i_redirect_pc;
    logic i_predict_taken;

    logic [31:0] i_correct_pc;

    wire [31:0] o_fetch_pc;

    wire [31:0] o_instr;
    wire [31:0] o_pc;
    wire [31:0] o_pc_plus4;
    wire [31:0] o_predicted_pc;

    wire o_predicted_taken;
    wire o_valid;

    integer tests = 0;

    if_stage dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),

        .i_stall_pc(i_stall_pc),
        .i_stall_if_id(i_stall_if_id),
        .i_flush_if_id(i_flush_if_id),

        .i_redirect_pc(i_redirect_pc),
        .i_predict_taken(i_predict_taken),
        .i_correct_pc(i_correct_pc),

        .o_fetch_pc(o_fetch_pc),

        .o_instr(o_instr),
        .o_pc(o_pc),
        .o_pc_plus4(o_pc_plus4),
        .o_predicted_pc(o_predicted_pc),
        .o_predicted_taken(o_predicted_taken),
        .o_valid(o_valid)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificacion automatica
    task check(
        input logic [31:0] fetch_pc,
        input logic [31:0] instr,
        input logic [31:0] pc,
        input logic [31:0] pc_plus4,
        input logic [31:0] predicted_pc,
        input logic predicted_taken,
        input logic valid
    );

        #1;

        if ({
            o_fetch_pc,
            o_instr,
            o_pc,
            o_pc_plus4,
            o_predicted_pc,
            o_predicted_taken,
            o_valid
        } !== {
            fetch_pc,
            instr,
            pc,
            pc_plus4,
            predicted_pc,
            predicted_taken,
            valid
        })

            $fatal(1,
                "FAIL: test=%0d fetch_pc=%h instr=%h pc=%h predicted_pc=%h taken=%b valid=%b",
                tests + 1,
                o_fetch_pc,
                o_instr,
                o_pc,
                o_predicted_pc,
                o_predicted_taken,
                o_valid);

        tests = tests + 1;

        $display(
            "PASS: test=%0d fetch_pc=%h instr=%h predicted_pc=%h valid=%b",
            tests,
            o_fetch_pc,
            o_instr,
            o_predicted_pc,
            o_valid);

    endtask

    // Redirigir PC
    task redirect(
        input logic [31:0] address
    );

        @(negedge i_clk);

        i_redirect_pc = 1;
        i_flush_if_id = 1;
        i_correct_pc = address;

        @(posedge i_clk);

        check(address,0,0,0,0,0,0);

        @(negedge i_clk);

        i_redirect_pc = 0;
        i_flush_if_id = 0;

    endtask

    initial begin

        $dumpfile("results/if_stage.vcd");
        $dumpvars(0, tb_if_stage);

        // Inicializar memoria con NOP
        for (int i = 0; i < 1024; i++)
            dut.imem.memory[i] = 32'h00000013;

        // Programa de prueba
        dut.imem.memory[0] = 32'h00A00093;
        dut.imem.memory[1] = 32'h01400113;
        dut.imem.memory[2] = 32'h00000463;
        dut.imem.memory[3] = 32'h008000EF;
        dut.imem.memory[4] = 32'h00008067;
        dut.imem.memory[5] = 32'h002081B3;
        dut.imem.memory[6] = 32'hFE000CE3;

        i_rst_n = 0;

        i_stall_pc = 0;
        i_stall_if_id = 0;
        i_flush_if_id = 0;

        i_redirect_pc = 0;
        i_predict_taken = 0;
        i_correct_pc = 0;

        // 1. Reset inicial
        #2;

        check(0,0,0,0,0,0,0);

        // 2. Primera instruccion
        @(negedge i_clk);

        i_rst_n = 1;

        @(posedge i_clk);

        check(
            4,
            32'h00A00093,
            0,4,4,0,1
        );

        // 3. Segunda instruccion
        @(posedge i_clk);

        check(
            8,
            32'h01400113,
            4,8,8,0,1
        );

        // 4. Branch predicho no tomado
        @(posedge i_clk);

        check(
            12,
            32'h00000463,
            8,12,12,0,1
        );

        // 5. JAL: salto directo
        @(posedge i_clk);

        check(
            20,
            32'h008000EF,
            12,16,20,1,1
        );

        // 6. Instruccion en destino JAL
        @(posedge i_clk);

        check(
            24,
            32'h002081B3,
            20,24,24,0,1
        );

        // 7. Branch hacia atras predicho tomado
        @(negedge i_clk);

        i_predict_taken = 1;

        @(posedge i_clk);

        check(
            16,
            32'hFE000CE3,
            24,28,16,1,1
        );

        // 8. JALR predicho secuencial
        @(posedge i_clk);

        check(
            20,
            32'h00008067,
            16,20,20,0,1
        );

        // 9. Stall del PC e IF/ID
        @(negedge i_clk);

        i_stall_pc = 1;
        i_stall_if_id = 1;

        @(posedge i_clk);

        check(
            20,
            32'h00008067,
            16,20,20,0,1
        );

        // 10. Mantener stall otro ciclo
        @(posedge i_clk);

        check(
            20,
            32'h00008067,
            16,20,20,0,1
        );

        // 11. Liberar stall
        @(negedge i_clk);

        i_stall_pc = 0;
        i_stall_if_id = 0;

        @(posedge i_clk);

        check(
            24,
            32'h002081B3,
            20,24,24,0,1
        );

        // 12. Redireccion desde EX
        redirect(8);

        // 13. Branch predicho tomado
        i_predict_taken = 1;

        @(posedge i_clk);

        check(
            16,
            32'h00000463,
            8,12,16,1,1
        );

        // 14. Redireccion tiene prioridad sobre stall
        @(negedge i_clk);

        i_stall_pc = 1;
        i_stall_if_id = 1;
        i_redirect_pc = 1;
        i_flush_if_id = 1;
        i_correct_pc = 4;

        @(posedge i_clk);

        check(4,0,0,0,0,0,0);

        // 15. Recuperacion
        @(negedge i_clk);

        i_stall_pc = 0;
        i_stall_if_id = 0;
        i_redirect_pc = 0;
        i_flush_if_id = 0;

        @(posedge i_clk);

        check(
            8,
            32'h01400113,
            4,8,8,0,1
        );

        // 16. Redirigir fuera de memoria
        redirect(4096);

        // 17. Instruccion fuera de rango
        @(posedge i_clk);

        check(
            4100,
            32'h00000013,
            4096,4100,4100,0,0
        );

        // 18. Redirigir a direccion desalineada
        redirect(2);

        // 19. Instruccion desalineada
        @(posedge i_clk);

        check(
            6,
            32'h00000013,
            2,6,6,0,0
        );

        // 20. Reset asincrono
        #2;

        i_rst_n = 0;

        check(0,0,0,0,0,0,0);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL IF STAGE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
