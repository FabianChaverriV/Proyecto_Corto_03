`timescale 1ns/1ps

module tb_ex_mem_reg;

    logic i_clk;
    logic i_rst_n;
    logic i_en;
    logic i_flush;

    logic [141:0] data_in;
    wire  [141:0] data_out;

    logic [141:0] pattern_a;
    logic [141:0] pattern_b;

    integer tests = 0;

    ex_mem_reg dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_en),
        .i_flush(i_flush),

        // Entradas
        .i_alu_result(data_in[141:110]),
        .i_auipc_result(data_in[109:78]),
        .i_store_data(data_in[77:46]),
        .i_pc_plus4(data_in[45:14]),

        .i_rd(data_in[13:9]),

        .i_valid(data_in[8]),
        .i_reg_write(data_in[7]),
        .i_mem_read(data_in[6]),
        .i_mem_write(data_in[5]),
        .i_mem_unsigned(data_in[4]),

        .i_result_src(data_in[3:2]),
        .i_mem_size(data_in[1:0]),

        // Salidas
        .o_alu_result(data_out[141:110]),
        .o_auipc_result(data_out[109:78]),
        .o_store_data(data_out[77:46]),
        .o_pc_plus4(data_out[45:14]),

        .o_rd(data_out[13:9]),

        .o_valid(data_out[8]),
        .o_reg_write(data_out[7]),
        .o_mem_read(data_out[6]),
        .o_mem_write(data_out[5]),
        .o_mem_unsigned(data_out[4]),

        .o_result_src(data_out[3:2]),
        .o_mem_size(data_out[1:0])
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificacion automatica
    task check(
        input logic [141:0] expected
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

        $dumpfile("results/ex_mem_reg.vcd");
        $dumpvars(0, tb_ex_mem_reg);

        i_rst_n = 0;
        i_en = 0;
        i_flush = 0;
        data_in = 0;

        pattern_a = {71{2'b10}};
        pattern_b = {71{2'b01}};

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

        // 6. Retener informacion
        @(negedge i_clk);

        i_en = 0;
        data_in = '1;

        @(posedge i_clk);
        check(pattern_b);

        // 7. Mantener informacion otro ciclo
        @(posedge i_clk);
        check(pattern_b);

        // 8. Habilitar nuevamente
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

        // 12. Prioridad de flush sobre enable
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
        data_in[8] = 0;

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

        // 18 a 159.
        // Verificar individualmente los 142 bits
        for (int i = 0; i < 142; i++) begin

            @(negedge i_clk);

            data_in = 0;
            data_in[i] = 1'b1;

            @(posedge i_clk);
            check(data_in);

        end

        // 160. Simular una instruccion SW
        @(negedge i_clk);

        data_in = {
            32'd116, // alu_result
            32'd0,   // auipc_result
            32'd50,  // store_data
            32'd4,   // pc_plus4
            5'd0,    // rd
            1'b1,    // valid
            1'b0,    // reg_write
            1'b0,    // mem_read
            1'b1,    // mem_write
            1'b0,    // mem_unsigned
            2'b00,   // result_src
            2'b10    // mem_size
        };

        @(posedge i_clk);
        check(data_in);

        // 161. Simular una instruccion LW
        @(negedge i_clk);

        data_in = {
            32'd116,
            32'd0,
            32'd0,
            32'd8,
            5'd5,
            1'b1,
            1'b1,
            1'b1,
            1'b0,
            1'b0,
            2'b01,
            2'b10
        };

        @(posedge i_clk);
        check(data_in);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL EX/MEM REGISTER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule
