`timescale 1ns/1ps

module tb_id_stage;

    logic i_clk;
    logic i_rst_n;
    logic i_flush_id_ex;

    logic i_wb_we;
    logic [4:0] i_wb_rd;
    logic [31:0] i_wb_data;

    logic [31:0] i_instr;
    logic [31:0] i_pc;
    logic [31:0] i_pc_plus4;
    logic [31:0] i_predicted_pc;
    logic i_predicted_taken;
    logic i_valid;

    wire o_id_valid;
    wire o_id_uses_rs1;
    wire o_id_uses_rs2;
    wire [4:0] o_id_rs1;
    wire [4:0] o_id_rs2;

    wire [31:0] o_pc;
    wire [31:0] o_pc_plus4;
    wire [31:0] o_predicted_pc;
    wire [31:0] o_rs1_data;
    wire [31:0] o_rs2_data;
    wire [31:0] o_imm;

    wire [4:0] o_rs1;
    wire [4:0] o_rs2;
    wire [4:0] o_rd;

    wire o_valid;
    wire o_predicted_taken;
    wire o_uses_rs1;
    wire o_uses_rs2;
    wire o_reg_write;
    wire o_mem_read;
    wire o_mem_write;
    wire o_mem_unsigned;
    wire o_alu_src_imm;
    wire o_branch;

    wire [3:0] o_alu_op;
    wire [2:0] o_funct3;
    wire [1:0] o_result_src;
    wire [1:0] o_mem_size;
    wire [1:0] o_jump;

    integer tests = 0;

    id_stage dut (.*);

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Verificar una condicion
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

    // Escribir en el Register File
    task write_register(
        input logic [4:0] rd,
        input logic [31:0] data
    );

        @(negedge i_clk);

        i_wb_we = 1;
        i_wb_rd = rd;
        i_wb_data = data;

        @(posedge i_clk);
        #1;

        @(negedge i_clk);

        i_wb_we = 0;

    endtask

    // Enviar instruccion desde IF/ID
    task decode(
        input logic [31:0] instr,
        input logic [31:0] pc
    );

        @(negedge i_clk);

        i_instr = instr;
        i_pc = pc;
        i_pc_plus4 = pc + 4;
        i_predicted_pc = pc + 4;
        i_predicted_taken = 0;
        i_valid = 1;
        i_flush_id_ex = 0;

        @(posedge i_clk);
        #1;

    endtask

    // Verificar burbuja
    task check_bubble(
        input string description
    );

        check(
            {
                o_pc,
                o_pc_plus4,
                o_predicted_pc,
                o_rs1_data,
                o_rs2_data,
                o_imm,
                o_rs1,
                o_rs2,
                o_rd,
                o_valid,
                o_predicted_taken,
                o_uses_rs1,
                o_uses_rs2,
                o_reg_write,
                o_mem_read,
                o_mem_write,
                o_mem_unsigned,
                o_alu_src_imm,
                o_branch,
                o_alu_op,
                o_funct3,
                o_result_src,
                o_mem_size,
                o_jump
            } === 230'd0,
            description
        );

    endtask

    initial begin

        $dumpfile("results/id_stage.vcd");
        $dumpvars(0, tb_id_stage);

        i_rst_n = 0;
        i_flush_id_ex = 0;

        i_wb_we = 0;
        i_wb_rd = 0;
        i_wb_data = 0;

        i_instr = 0;
        i_pc = 0;
        i_pc_plus4 = 0;
        i_predicted_pc = 0;
        i_predicted_taken = 0;
        i_valid = 0;

        #2;

        // 1. Reset inicial
        check_bubble("Reset inicial");

        @(negedge i_clk);
        i_rst_n = 1;

        // Inicializar registros
        write_register(5'd1, 32'd10);
        write_register(5'd2, 32'd20);
        write_register(5'd4, 32'hFFFFFFFF);

        // ADD x3, x1, x2
        decode(32'h002081B3, 32'd0);

        // 2
        check(
            o_valid && o_reg_write,
            "ADD valid y reg_write"
        );

        // 3
        check(
            o_rs1 == 1 &&
            o_rs2 == 2 &&
            o_rd == 3,
            "ADD campos de registros"
        );

        // 4
        check(
            o_rs1_data == 10 &&
            o_rs2_data == 20,
            "ADD operandos"
        );

        // 5
        check(
            o_alu_op == 0 &&
            !o_alu_src_imm &&
            o_result_src == 0,
            "ADD control ALU"
        );

        // 6
        check(
            o_uses_rs1 && o_uses_rs2 &&
            !o_mem_read && !o_mem_write,
            "ADD uso de registros"
        );

        // 7
        check(
            o_pc == 0 &&
            o_pc_plus4 == 4 &&
            o_predicted_pc == 4,
            "ADD informacion PC"
        );

        // SUB x3, x2, x1
        decode(32'h401101B3, 32'd4);

        // 8
        check(
            o_valid &&
            o_alu_op == 1 &&
            o_rs1_data == 20 &&
            o_rs2_data == 10,
            "SUB decodificacion"
        );

        // ADDI x5, x1, -4
        decode(32'hFFC08293, 32'd8);

        // 9
        check(
            o_imm == 32'hFFFFFFFC,
            "ADDI inmediato negativo"
        );

        // 10
        check(
            o_valid &&
            o_reg_write &&
            o_alu_src_imm &&
            o_uses_rs1 &&
            !o_uses_rs2 &&
            o_rd == 5,
            "ADDI control"
        );

        // LW x5, 16(x1)
        decode(32'h0100A283, 32'd12);

        // 11
        check(
            o_valid &&
            o_mem_read &&
            !o_mem_write &&
            o_reg_write,
            "LW control memoria"
        );

        // 12
        check(
            o_imm == 16 &&
            o_mem_size == 2'b10 &&
            o_result_src == 2'b01 &&
            o_rs1_data == 10 &&
            o_rd == 5 &&
            o_uses_rs1 &&
            !o_uses_rs2,
            "LW datos y configuracion"
        );

        // SW x2, 16(x1)
        decode(32'h0020A823, 32'd16);

        // 13
        check(
            o_valid &&
            o_mem_write &&
            !o_mem_read &&
            !o_reg_write,
            "SW control memoria"
        );

        // 14
        check(
            o_imm == 16 &&
            o_rs1_data == 10 &&
            o_rs2_data == 20 &&
            o_mem_size == 2'b10 &&
            o_uses_rs1 &&
            o_uses_rs2,
            "SW datos"
        );

        // LBU x5, 0(x1)
        decode(32'h0000C283, 32'd20);

        // 15
        check(
            o_valid &&
            o_mem_read &&
            o_mem_unsigned &&
            o_mem_size == 2'b00,
            "LBU sin signo"
        );

        // BEQ x1, x2, +8
        @(negedge i_clk);

        i_instr = 32'h00208463;
        i_pc = 24;
        i_pc_plus4 = 28;
        i_predicted_pc = 32;
        i_predicted_taken = 1;

        @(posedge i_clk);
        #1;

        // 16
        check(
            o_valid &&
            o_branch &&
            o_funct3 == 0 &&
            o_imm == 8 &&
            !o_reg_write,
            "BEQ decodificacion"
        );

        // 17
        check(
            o_predicted_taken &&
            o_predicted_pc == 32 &&
            o_pc == 24 &&
            o_pc_plus4 == 28,
            "BEQ informacion prediccion"
        );

        // LUI x6, 0x12345
        decode(32'h12345337, 32'd28);

        // 18
        check(
            o_valid &&
            o_imm == 32'h12345000 &&
            o_alu_op == 10 &&
            o_reg_write &&
            o_alu_src_imm &&
            !o_uses_rs1 &&
            !o_uses_rs2,
            "LUI decodificacion"
        );

        // AUIPC x6, 0x1
        decode(32'h00001317, 32'd32);

        // 19
        check(
            o_valid &&
            o_imm == 32'h00001000 &&
            o_result_src == 2'b11 &&
            o_reg_write,
            "AUIPC decodificacion"
        );

        // JAL x1, +8
        decode(32'h008000EF, 32'd36);

        // 20
        check(
            o_valid &&
            o_jump == 2'b01 &&
            o_result_src == 2'b10 &&
            o_imm == 8 &&
            o_rd == 1 &&
            o_reg_write &&
            !o_uses_rs1 &&
            !o_uses_rs2,
            "JAL decodificacion"
        );

        // JALR x0, 0(x1)
        decode(32'h00008067, 32'd40);

        // 21
        check(
            o_valid &&
            o_jump == 2'b10 &&
            o_result_src == 2'b10 &&
            o_rs1_data == 10 &&
            o_uses_rs1 &&
            !o_uses_rs2 &&
            o_rd == 0,
            "JALR decodificacion"
        );

        // 22. Deteccion de riesgos antes del reloj
        @(negedge i_clk);

        i_instr = 32'h002081B3;

        #1;

        check(
            o_id_valid &&
            o_id_uses_rs1 &&
            o_id_uses_rs2 &&
            o_id_rs1 == 1 &&
            o_id_rs2 == 2,
            "Hazard Detection salidas combinacionales"
        );

        // 23. ADDI no utiliza rs2
        i_instr = 32'h00208293;

        #1;

        check(
            o_id_valid &&
            o_id_uses_rs1 &&
            !o_id_uses_rs2,
            "Hazard Detection evita dependencia falsa"
        );

        // 24. Flush ID/EX
        @(negedge i_clk);

        i_flush_id_ex = 1;

        @(posedge i_clk);
        #1;

        check_bubble("Flush ID/EX");

        // 25. Flush no invalida informacion actual de ID
        check(
            o_id_valid && o_id_uses_rs1,
            "Hazard Detection independiente del flush"
        );

        // 26. Recuperacion
        decode(32'h002081B3, 32'd44);

        check(
            o_valid &&
            o_rs1_data == 10 &&
            o_rs2_data == 20,
            "Recuperacion despues del flush"
        );

        // 27. Instruccion ilegal
        decode(32'hFFFFFFFF, 32'd48);

        check(
            !o_id_valid,
            "Instruccion ilegal detectada"
        );

        // 28
        check_bubble("Instruccion ilegal genera burbuja");

        // 29. Entrada invalida desde IF/ID
        @(negedge i_clk);

        i_instr = 32'h002081B3;
        i_valid = 0;

        @(posedge i_clk);
        #1;

        check_bubble("IF/ID invalido genera burbuja");

        // 30
        check(
            !o_id_valid &&
            !o_id_uses_rs1 &&
            !o_id_uses_rs2,
            "Hazard Detection ignora burbuja"
        );

        // 31. Bypass WB hacia ID
        @(negedge i_clk);

        i_valid = 1;
        i_instr = 32'h002081B3;

        i_wb_we = 1;
        i_wb_rd = 1;
        i_wb_data = 99;

        @(posedge i_clk);
        #1;

        check(
            o_valid &&
            o_rs1_data == 99 &&
            o_rs2_data == 20,
            "Bypass WB hacia ID"
        );

        // 32. Confirmar escritura permanente
        @(negedge i_clk);

        i_wb_we = 0;

        @(posedge i_clk);
        #1;

        check(
            o_rs1_data == 99,
            "Escritura permanente Register File"
        );

        // 33. Intentar modificar x0
        write_register(5'd0, 32'd123);

        // ADD x3, x0, x0
        decode(32'h000001B3, 32'd52);

        check(
            o_valid &&
            o_rs1_data == 0 &&
            o_rs2_data == 0,
            "Registro x0 permanece en cero"
        );

        // 34. Reset asincrono
        #2;

        i_rst_n = 0;

        #1;

        check_bubble("Reset asincrono ID/EX");

        // 35. Confirmar reset del Register File
        @(negedge i_clk);

        i_rst_n = 1;
        i_instr = 32'h002081B3;

        @(posedge i_clk);
        #1;

        check(
            o_valid &&
            o_rs1_data == 0 &&
            o_rs2_data == 0,
            "Reset del Register File"
        );

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL ID STAGE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule