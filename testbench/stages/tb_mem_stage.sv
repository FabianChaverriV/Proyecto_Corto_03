`timescale 1ns/1ps

module tb_mem_stage;

    logic i_clk;
    logic i_rst_n;

    logic [31:0] i_alu_result;
    logic [31:0] i_auipc_result;
    logic [31:0] i_store_data;
    logic [31:0] i_pc_plus4;

    logic [4:0] i_rd;

    logic i_valid;
    logic i_reg_write;
    logic i_mem_read;
    logic i_mem_write;
    logic i_mem_unsigned;

    logic [1:0] i_result_src;
    logic [1:0] i_mem_size;

    wire [31:0] o_alu_result;
    wire [31:0] o_auipc_result;
    wire [31:0] o_load_data;
    wire [31:0] o_pc_plus4;

    wire [4:0] o_rd;

    wire o_valid;
    wire o_reg_write;
    wire [1:0] o_result_src;

    wire [31:0] o_ex_forward_data;

    integer tests = 0;

    mem_stage dut (.*);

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

    // Configuracion inicial
    task defaults;

        i_alu_result = 30;
        i_auipc_result = 0;
        i_store_data = 0;
        i_pc_plus4 = 104;

        i_rd = 5;

        i_valid = 1;
        i_reg_write = 1;

        i_mem_read = 0;
        i_mem_write = 0;
        i_mem_unsigned = 0;

        i_result_src = 2'b00;
        i_mem_size = 2'b10;

    endtask

    // Preparar siguiente instruccion
    task prepare;

        @(negedge i_clk);
        defaults();

    endtask

    // Avanzar hacia MEM/WB
    task advance;

        @(posedge i_clk);
        #1;

    endtask

    // Verificar burbuja
    task check_bubble(
        input string description
    );

        check(
            {
                o_alu_result,
                o_auipc_result,
                o_load_data,
                o_pc_plus4,
                o_rd,
                o_valid,
                o_reg_write,
                o_result_src
            } === 137'd0,
            description
        );

    endtask

    // Preparar escritura
    task store(
        input logic [31:0] address,
        input logic [31:0] data,
        input logic [1:0] size
    );

        prepare();

        i_alu_result = address;
        i_store_data = data;

        i_mem_write = 1;
        i_reg_write = 0;
        i_mem_size = size;

        advance();

    endtask

    // Preparar lectura
    task load(
        input logic [31:0] address,
        input logic [1:0] size,
        input logic unsigned_load
    );

        prepare();

        i_alu_result = address;

        i_mem_read = 1;
        i_reg_write = 1;

        i_mem_size = size;
        i_mem_unsigned = unsigned_load;
        i_result_src = 2'b01;

        advance();

    endtask

    initial begin

        $dumpfile("results/mem_stage.vcd");
        $dumpvars(0, tb_mem_stage);

        // Inicializar memoria desde el testbench
        for (int i = 0; i < 4096; i++)
            dut.dmem.memory[i] = 8'd0;

        defaults();

        i_rst_n = 0;
        i_valid = 0;

        #2;

        // 1. Reset inicial
        check_bubble("Reset inicial");

        // 2. Forwarding durante reset
        check(
            o_ex_forward_data == 0,
            "Reset deshabilita forwarding"
        );

        // ADD
        prepare();

        i_rst_n = 1;

        #1;

        // 3
        check(
            o_ex_forward_data == 30,
            "Forwarding resultado ALU"
        );

        advance();

        // 4
        check(
            o_valid &&
            o_alu_result == 30 &&
            o_rd == 5 &&
            o_reg_write,
            "ADD propagacion MEM/WB"
        );

        // AUIPC
        prepare();

        i_auipc_result = 32'h00001100;
        i_result_src = 2'b11;

        #1;

        // 5
        check(
            o_ex_forward_data == 32'h00001100,
            "Forwarding AUIPC"
        );

        advance();

        // 6
        check(
            o_auipc_result == 32'h00001100 &&
            o_result_src == 2'b11,
            "AUIPC propagacion"
        );

        // JAL
        prepare();

        i_result_src = 2'b10;
        i_pc_plus4 = 204;

        #1;

        // 7
        check(
            o_ex_forward_data == 204,
            "Forwarding PC mas 4"
        );

        advance();

        // 8
        check(
            o_pc_plus4 == 204 &&
            o_result_src == 2'b10,
            "JAL propagacion"
        );

        // 9. SW
        store(
            32'd100,
            32'h12345678,
            2'b10
        );

        check(
            dut.dmem.memory[100] == 8'h78 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h34 &&
            dut.dmem.memory[103] == 8'h12,
            "SW almacenamiento Little Endian"
        );

        // 10
        check(
            o_valid &&
            !o_reg_write &&
            o_ex_forward_data == 0,
            "SW sin escritura de registro"
        );

        // 11. LW
        load(100, 2'b10, 0);

        check(
            o_valid &&
            o_load_data == 32'h12345678 &&
            o_result_src == 2'b01 &&
            o_reg_write,
            "LW lectura completa"
        );

        // 12
        check(
            o_ex_forward_data == 0,
            "LW no adelanta direccion de memoria"
        );

        // 13. LH
        load(100, 2'b01, 0);

        check(
            o_load_data == 32'h00005678,
            "LH lectura halfword"
        );

        // 14. LB
        load(100, 2'b00, 0);

        check(
            o_load_data == 32'h00000078,
            "LB lectura byte"
        );

        // 15. SB
        store(100, 32'h00000080, 2'b00);

        check(
            dut.dmem.memory[100] == 8'h80 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h34 &&
            dut.dmem.memory[103] == 8'h12,
            "SB conserva bytes vecinos"
        );

        // 16. LB negativo
        load(100, 2'b00, 0);

        check(
            o_load_data == 32'hFFFFFF80,
            "LB extension de signo"
        );

        // 17. LBU
        load(100, 2'b00, 1);

        check(
            o_load_data == 32'h00000080,
            "LBU extension con ceros"
        );

        // 18. SH
        store(102, 32'h00008001, 2'b01);

        check(
            dut.dmem.memory[100] == 8'h80 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h01 &&
            dut.dmem.memory[103] == 8'h80,
            "SH escritura de dos bytes"
        );

        // 19. LH negativo
        load(102, 2'b01, 0);

        check(
            o_load_data == 32'hFFFF8001,
            "LH extension de signo"
        );

        // 20. LHU
        load(102, 2'b01, 1);

        check(
            o_load_data == 32'h00008001,
            "LHU extension con ceros"
        );

        // 21. LW actualizado
        load(100, 2'b10, 0);

        check(
            o_load_data == 32'h80015680,
            "LW despues de SB y SH"
        );

        // 22. LW desalineado
        load(101, 2'b10, 0);

        check_bubble("LW desalineado invalidado");

        // 23. SW desalineado
        store(101, 32'hFFFFFFFF, 2'b10);

        check_bubble("SW desalineado invalidado");

        // 24
        check(
            dut.dmem.memory[100] == 8'h80 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h01 &&
            dut.dmem.memory[103] == 8'h80 &&
            dut.dmem.memory[104] == 8'h00,
            "SW desalineado no modifica memoria"
        );

        // 25. Lectura fuera de rango
        load(4096, 2'b10, 0);

        check_bubble("Lectura fuera de rango");

        // 26. Escritura fuera de rango
        store(4096, 32'hFFFFFFFF, 2'b10);

        check_bubble("Escritura fuera de rango");

        // 27. Ultima palabra valida
        store(4092, 32'hDEADBEEF, 2'b10);

        check(
            o_valid,
            "Ultima palabra valida"
        );

        // 28
        load(4092, 2'b10, 0);

        check(
            o_valid &&
            o_load_data == 32'hDEADBEEF,
            "Lectura ultima palabra"
        );

        // 29. Tamano reservado
        load(100, 2'b11, 0);

        check_bubble("Tamano de memoria invalido");

        // 30. Lectura y escritura simultaneas
        prepare();

        i_alu_result = 100;
        i_mem_read = 1;
        i_mem_write = 1;
        i_store_data = 32'hFFFFFFFF;

        advance();

        check_bubble("Acceso simultaneo invalido");

        // 31
        check(
            dut.dmem.memory[100] == 8'h80 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h01 &&
            dut.dmem.memory[103] == 8'h80,
            "Acceso simultaneo no modifica memoria"
        );

        // 32. Instruccion invalida
        prepare();

        i_valid = 0;
        i_mem_write = 1;
        i_alu_result = 100;
        i_store_data = 32'hFFFFFFFF;

        advance();

        check_bubble("Instruccion invalida");

        // 33
        check(
            dut.dmem.memory[100] == 8'h80 &&
            dut.dmem.memory[101] == 8'h56 &&
            dut.dmem.memory[102] == 8'h01 &&
            dut.dmem.memory[103] == 8'h80,
            "Instruccion invalida no escribe memoria"
        );

        // 34. Registro destino x0
        prepare();

        i_rd = 0;

        #1;

        check(
            o_ex_forward_data == 0,
            "Forwarding ignora x0"
        );

        advance();

        // 35. RegWrite deshabilitado
        prepare();

        i_reg_write = 0;

        #1;

        check(
            o_ex_forward_data == 0,
            "Forwarding requiere RegWrite"
        );

        advance();

        // 36. Recuperacion
        prepare();

        advance();

        check(
            o_valid &&
            o_alu_result == 30,
            "Recuperacion despues de accesos invalidos"
        );

        // 37. Reset asincrono
        #2;

        i_rst_n = 0;

        #1;

        check_bubble("Reset asincrono MEM/WB");

        // 38
        check(
            o_ex_forward_data == 0,
            "Reset bloquea forwarding"
        );

        // 39. Memoria conserva contenido
        @(negedge i_clk);

        i_rst_n = 1;

        load(100, 2'b10, 0);

        check(
            o_valid &&
            o_load_data == 32'h80015680,
            "Memoria conserva datos despues de reset"
        );

        // 40. Recuperacion de forwarding
        prepare();

        #1;

        check(
            o_ex_forward_data == 30,
            "Forwarding despues del reset"
        );

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL MEM STAGE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule