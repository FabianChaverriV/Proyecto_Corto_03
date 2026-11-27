`timescale 1ns/1ps

module tb_if_id_reg;

    logic i_clk;
    logic i_rst_n;
    logic i_en;
    logic i_flush;

    logic [31:0] i_instr;
    logic [31:0] i_pc;
    logic [31:0] i_pc_plus4;
    logic [31:0] i_predicted_pc;
    logic i_predicted_taken;
    logic i_valid;

    logic [31:0] o_instr;
    logic [31:0] o_pc;
    logic [31:0] o_pc_plus4;
    logic [31:0] o_predicted_pc;
    logic o_predicted_taken;
    logic o_valid;

    integer tests = 0;

    if_id_reg dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_en),
        .i_flush(i_flush),

        .i_instr(i_instr),
        .i_pc(i_pc),
        .i_pc_plus4(i_pc_plus4),
        .i_predicted_pc(i_predicted_pc),
        .i_predicted_taken(i_predicted_taken),
        .i_valid(i_valid),

        .o_instr(o_instr),
        .o_pc(o_pc),
        .o_pc_plus4(o_pc_plus4),
        .o_predicted_pc(o_predicted_pc),
        .o_predicted_taken(o_predicted_taken),
        .o_valid(o_valid)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificar todos los campos
    task check(
        input logic [31:0] instr,
        input logic [31:0] pc,
        input logic [31:0] pc_plus4,
        input logic [31:0] predicted_pc,
        input logic predicted_taken,
        input logic valid
    );

        #1;

        if ({
            o_instr,
            o_pc,
            o_pc_plus4,
            o_predicted_pc,
            o_predicted_taken,
            o_valid
        } !== {
            instr,
            pc,
            pc_plus4,
            predicted_pc,
            predicted_taken,
            valid
        })

            $fatal(1,
                "FAIL: test=%0d instr=%h pc=%h valid=%b",
                tests + 1,
                o_instr,
                o_pc,
                o_valid);

        tests = tests + 1;

        $display(
            "PASS: test=%0d instr=%h pc=%h predicted_pc=%h valid=%b",
            tests,
            o_instr,
            o_pc,
            o_predicted_pc,
            o_valid);

    endtask

    // Verificar registro vacio
    task check_empty;

        check(0,0,0,0,0,0);

    endtask

    initial begin

        $dumpfile("results/if_id_reg.vcd");
        $dumpvars(0, tb_if_id_reg);

        i_rst_n = 0;
        i_en = 0;
        i_flush = 0;

        i_instr = 0;
        i_pc = 0;
        i_pc_plus4 = 0;
        i_predicted_pc = 0;
        i_predicted_taken = 0;
        i_valid = 0;

        // 1. Reset inicial
        #2;
        check_empty();

        // 2. Capturar primera instruccion
        @(negedge i_clk);

        i_rst_n = 1;
        i_en = 1;

        i_instr = 32'h00A00093;
        i_pc = 32'h00000000;
        i_pc_plus4 = 32'h00000004;
        i_predicted_pc = 32'h00000004;
        i_predicted_taken = 0;
        i_valid = 1;

        @(posedge i_clk);

        check(32'h00A00093,0,4,4,0,1);

        // 3. Cambiar entradas antes del flanco
        @(negedge i_clk);

        i_instr = 32'h01400113;
        i_pc = 4;
        i_pc_plus4 = 8;
        i_predicted_pc = 8;

        // Debe conservar la informacion anterior
        check(32'h00A00093,0,4,4,0,1);

        // 4. Capturar segunda instruccion
        @(posedge i_clk);

        check(32'h01400113,4,8,8,0,1);

        // 5. Stall
        @(negedge i_clk);

        i_en = 0;
        i_instr = 32'h002081B3;
        i_pc = 8;
        i_pc_plus4 = 12;
        i_predicted_pc = 12;

        @(posedge i_clk);

        check(32'h01400113,4,8,8,0,1);

        // 6. Mantener stall durante otro ciclo
        @(posedge i_clk);

        check(32'h01400113,4,8,8,0,1);

        // 7. Liberar stall
        @(negedge i_clk);

        i_en = 1;

        @(posedge i_clk);

        check(32'h002081B3,8,12,12,0,1);

        // 8. Capturar salto predicho como tomado
        @(negedge i_clk);

        i_instr = 32'h00000463;
        i_pc = 12;
        i_pc_plus4 = 16;
        i_predicted_pc = 20;
        i_predicted_taken = 1;

        @(posedge i_clk);

        check(32'h00000463,12,16,20,1,1);

        // 9. Flush con enable activo
        @(negedge i_clk);

        i_flush = 1;
        i_en = 1;

        @(posedge i_clk);

        check_empty();

        // 10. Recuperacion despues del flush
        @(negedge i_clk);

        i_flush = 0;
        i_instr = 32'h00302023;
        i_pc = 20;
        i_pc_plus4 = 24;
        i_predicted_pc = 24;
        i_predicted_taken = 0;
        i_valid = 1;

        @(posedge i_clk);

        check(32'h00302023,20,24,24,0,1);

        // 11. Flush tiene prioridad sobre stall
        @(negedge i_clk);

        i_en = 0;
        i_flush = 1;

        @(posedge i_clk);

        check_empty();

        // 12. Capturar instruccion invalida
        @(negedge i_clk);

        i_en = 1;
        i_flush = 0;
        i_valid = 0;

        i_instr = 32'hFFFFFFFF;
        i_pc = 24;
        i_pc_plus4 = 28;
        i_predicted_pc = 28;

        @(posedge i_clk);

        check(32'hFFFFFFFF,24,28,28,0,0);

        // 13. Capturar nuevamente datos validos
        @(negedge i_clk);

        i_valid = 1;
        i_instr = 32'h00000013;
        i_pc = 28;
        i_pc_plus4 = 32;
        i_predicted_pc = 32;

        @(posedge i_clk);

        check(32'h00000013,28,32,32,0,1);

        // 14. Reset asincrono fuera del flanco
        #2;

        i_rst_n = 0;

        check_empty();

        // 15. Reset tiene prioridad sobre enable
        @(posedge i_clk);

        check_empty();

        // 16. Reset tiene prioridad sobre flush
        @(negedge i_clk);

        i_flush = 1;

        @(posedge i_clk);

        check_empty();

        // 17. Recuperacion despues del reset
        @(negedge i_clk);

        i_rst_n = 1;
        i_flush = 0;
        i_en = 1;

        i_instr = 32'h00A00093;
        i_pc = 0;
        i_pc_plus4 = 4;
        i_predicted_pc = 4;
        i_predicted_taken = 0;
        i_valid = 1;

        @(posedge i_clk);

        check(32'h00A00093,0,4,4,0,1);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL IF/ID REGISTER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
    