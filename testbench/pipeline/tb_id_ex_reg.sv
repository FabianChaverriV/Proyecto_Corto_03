`timescale 1ns/1ps

module tb_id_ex_reg;

    logic i_clk;
    logic i_rst_n;
    logic i_en;
    logic i_flush;

    logic [229:0] data_in;
    wire  [229:0] data_out;

    logic [229:0] pattern_a;
    logic [229:0] pattern_b;

    integer tests = 0;

    id_ex_reg dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_en),
        .i_flush(i_flush),

        // Entradas
        .i_pc(data_in[229:198]),
        .i_pc_plus4(data_in[197:166]),
        .i_predicted_pc(data_in[165:134]),
        .i_rs1_data(data_in[133:102]),
        .i_rs2_data(data_in[101:70]),
        .i_imm(data_in[69:38]),

        .i_rs1(data_in[37:33]),
        .i_rs2(data_in[32:28]),
        .i_rd(data_in[27:23]),

        .i_valid(data_in[22]),
        .i_predicted_taken(data_in[21]),
        .i_uses_rs1(data_in[20]),
        .i_uses_rs2(data_in[19]),
        .i_reg_write(data_in[18]),
        .i_mem_read(data_in[17]),
        .i_mem_write(data_in[16]),
        .i_mem_unsigned(data_in[15]),
        .i_alu_src_imm(data_in[14]),
        .i_branch(data_in[13]),

        .i_alu_op(data_in[12:9]),
        .i_funct3(data_in[8:6]),
        .i_result_src(data_in[5:4]),
        .i_mem_size(data_in[3:2]),
        .i_jump(data_in[1:0]),

        // Salidas
        .o_pc(data_out[229:198]),
        .o_pc_plus4(data_out[197:166]),
        .o_predicted_pc(data_out[165:134]),
        .o_rs1_data(data_out[133:102]),
        .o_rs2_data(data_out[101:70]),
        .o_imm(data_out[69:38]),

        .o_rs1(data_out[37:33]),
        .o_rs2(data_out[32:28]),
        .o_rd(data_out[27:23]),

        .o_valid(data_out[22]),
        .o_predicted_taken(data_out[21]),
        .o_uses_rs1(data_out[20]),
        .o_uses_rs2(data_out[19]),
        .o_reg_write(data_out[18]),
        .o_mem_read(data_out[17]),
        .o_mem_write(data_out[16]),
        .o_mem_unsigned(data_out[15]),
        .o_alu_src_imm(data_out[14]),
        .o_branch(data_out[13]),

        .o_alu_op(data_out[12:9]),
        .o_funct3(data_out[8:6]),
        .o_result_src(data_out[5:4]),
        .o_mem_size(data_out[3:2]),
        .o_jump(data_out[1:0])
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificar los 230 bits
    task check(
        input logic [229:0] expected
    );

        #1;

        if (data_out !== expected)
            $fatal(1,
                "FAIL: test=%0d esperado=%h obtenido=%h",
                tests + 1,
                expected,
                data_out);

        tests = tests + 1;

        $display(
            "PASS: test=%0d valid=%b data=%h",
            tests,
            dut.o_valid,
            data_out);

    endtask

    initial begin

        $dumpfile("results/id_ex_reg.vcd");
        $dumpvars(0, tb_id_ex_reg);

        i_rst_n = 0;
        i_en = 0;
        i_flush = 0;
        data_in = 0;

        // Patrones diferentes para verificar conexiones
        pattern_a = {115{2'b10}};
        pattern_b = {115{2'b01}};

        // 1. Reset inicial
        #2;
        check(0);

        // 2. Capturar todos los bits en 1
        @(negedge i_clk);

        i_rst_n = 1;
        i_en = 1;
        data_in = '1;

        @(posedge i_clk);
        check('1);

        // 3. Cambiar entradas sin flanco
        @(negedge i_clk);

        data_in = pattern_a;
        check('1);

        // 4. Capturar patron A
        @(posedge i_clk);
        check(pattern_a);

        // 5. Capturar patron B
        @(negedge i_clk);

        data_in = pattern_b;

        @(posedge i_clk);
        check(pattern_b);

        // 6. Stall
        @(negedge i_clk);

        i_en = 0;
        data_in = '1;

        @(posedge i_clk);
        check(pattern_b);

        // 7. Mantener stall
        @(posedge i_clk);
        check(pattern_b);

        // 8. Liberar stall
        @(negedge i_clk);

        i_en = 1;

        @(posedge i_clk);
        check('1);

        // 9. Flush sin flanco
        @(negedge i_clk);

        i_flush = 1;
        check('1);

        // 10. Flush sincrono
        @(posedge i_clk);
        check(0);

        // 11. Recuperacion
        @(negedge i_clk);

        i_flush = 0;
        data_in = pattern_a;

        @(posedge i_clk);
        check(pattern_a);

        // 12. Flush tiene prioridad sobre stall
        @(negedge i_clk);

        i_en = 0;
        i_flush = 1;

        @(posedge i_clk);
        check(0);

        // 13. Capturar datos nuevamente
        @(negedge i_clk);

        i_en = 1;
        i_flush = 0;
        data_in = '1;

        @(posedge i_clk);
        check('1);

        // 14. Propagar instruccion invalida
        @(negedge i_clk);

        data_in = '1;
        data_in[22] = 0;

        @(posedge i_clk);
        check(data_in);

        // 15. Reset asincrono
        #2;

        i_rst_n = 0;
        check(0);

        // 16. Reset con enable activo
        @(posedge i_clk);
        check(0);

        // 17. Recuperacion despues del reset
        @(negedge i_clk);

        i_rst_n = 1;
        data_in = pattern_b;

        @(posedge i_clk);
        check(pattern_b);

        // 18 a 247.
        // Verificar individualmente cada bit
        for (int i = 0; i < 230; i++) begin

            @(negedge i_clk);

            data_in = 0;
            data_in[i] = 1'b1;

            @(posedge i_clk);
            check(data_in);

        end

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL ID/EX REGISTER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule