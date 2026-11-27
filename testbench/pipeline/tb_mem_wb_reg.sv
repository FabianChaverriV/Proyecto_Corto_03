`timescale 1ns/1ps

module tb_mem_wb_reg;

    logic i_clk;
    logic i_rst_n;
    logic i_en;
    logic i_flush;

    logic [136:0] data_in;
    wire  [136:0] data_out;

    logic [136:0] pattern_a;
    logic [136:0] pattern_b;

    integer tests = 0;

    mem_wb_reg dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_en(i_en),
        .i_flush(i_flush),

        // Entradas
        .i_alu_result(data_in[136:105]),
        .i_auipc_result(data_in[104:73]),
        .i_load_data(data_in[72:41]),
        .i_pc_plus4(data_in[40:9]),

        .i_rd(data_in[8:4]),

        .i_valid(data_in[3]),
        .i_reg_write(data_in[2]),
        .i_result_src(data_in[1:0]),

        // Salidas
        .o_alu_result(data_out[136:105]),
        .o_auipc_result(data_out[104:73]),
        .o_load_data(data_out[72:41]),
        .o_pc_plus4(data_out[40:9]),

        .o_rd(data_out[8:4]),

        .o_valid(data_out[3]),
        .o_reg_write(data_out[2]),
        .o_result_src(data_out[1:0])
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificacion automatica
    task check(
        input logic [136:0] expected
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
            "PASS: test=%0d valid=%b rd=%d data=%h",
            tests,
            dut.o_valid,
            dut.o_rd,
            data_out);

    endtask

    initial begin

        $dumpfile("results/mem_wb_reg.vcd");
        $dumpvars(0, tb_mem_wb_reg);

        i_rst_n = 0;
        i_en = 0;
        i_flush = 0;
        data_in = 0;

        pattern_a = {1'b1, {68{2'b01}}};
        pattern_b = ~pattern_a;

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
        data_in[3] = 0;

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

        // 18 a 154.
        // Verificar individualmente los 137 bits
        for (int i = 0; i < 137; i++) begin

            @(negedge i_clk);

            data_in = 0;
            data_in[i] = 1'b1;

            @(posedge i_clk);
            check(data_in);

        end

        // 155. Paquete de una instruccion ADD
        @(negedge i_clk);

        data_in = {
            32'd30,  // alu_result
            32'd0,   // auipc_result
            32'd0,   // load_data
            32'd4,   // pc_plus4
            5'd5,    // rd
            1'b1,    // valid
            1'b1,    // reg_write
            2'b00    // result_src
        };

        @(posedge i_clk);
        check(data_in);

        // 156. Paquete de una instruccion LW
        @(negedge i_clk);

        data_in = {
            32'd116,
            32'd0,
            32'd50,
            32'd8,
            5'd6,
            1'b1,
            1'b1,
            2'b01
        };

        @(posedge i_clk);
        check(data_in);

        // 157. Paquete de una instruccion JAL
        @(negedge i_clk);

        data_in = {
            32'd0,
            32'd0,
            32'd0,
            32'd12,
            5'd1,
            1'b1,
            1'b1,
            2'b10
        };

        @(posedge i_clk);
        check(data_in);

        // 158. Paquete de una instruccion AUIPC
        @(negedge i_clk);

        data_in = {
            32'd0,
            32'h0000100C,
            32'd0,
            32'd16,
            5'd7,
            1'b1,
            1'b1,
            2'b11
        };

        @(posedge i_clk);
        check(data_in);

        // 159. Instruccion SW sin escritura de registro
        @(negedge i_clk);

        data_in = {
            32'd116,
            32'd0,
            32'd0,
            32'd20,
            5'd0,
            1'b1,
            1'b0,
            2'b00
        };

        @(posedge i_clk);
        check(data_in);

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL MEM/WB REGISTER TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule