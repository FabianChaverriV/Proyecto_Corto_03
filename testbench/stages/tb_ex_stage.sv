`timescale 1ns/1ps

module tb_ex_stage;

    logic i_clk;
    logic i_rst_n;

    logic [31:0] i_pc;
    logic [31:0] i_pc_plus4;
    logic [31:0] i_predicted_pc;
    logic [31:0] i_rs1_data;
    logic [31:0] i_rs2_data;
    logic [31:0] i_imm;

    logic [4:0] i_rs1;
    logic [4:0] i_rs2;
    logic [4:0] i_rd;

    logic i_valid;
    logic i_predicted_taken;
    logic i_uses_rs1;
    logic i_uses_rs2;
    logic i_reg_write;
    logic i_mem_read;
    logic i_mem_write;
    logic i_mem_unsigned;
    logic i_alu_src_imm;
    logic i_branch;

    logic [3:0] i_alu_op;
    logic [2:0] i_funct3;
    logic [1:0] i_result_src;
    logic [1:0] i_mem_size;
    logic [1:0] i_jump;

    logic [1:0] i_forward_a;
    logic [1:0] i_forward_b;

    logic [31:0] i_ex_forward_data;
    logic [31:0] i_wb_data;

    wire [31:0] o_alu_result;
    wire [31:0] o_auipc_result;
    wire [31:0] o_store_data;
    wire [31:0] o_pc_plus4;

    wire [4:0] o_rd;

    wire o_valid;
    wire o_reg_write;
    wire o_mem_read;
    wire o_mem_write;
    wire o_mem_unsigned;

    wire [1:0] o_result_src;
    wire [1:0] o_mem_size;

    wire o_mispredict;
    wire [31:0] o_correct_pc;

    wire o_update_valid;
    wire o_actual_taken;
    wire [31:0] o_update_pc;

    integer tests = 0;

    ex_stage dut (.*);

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

    // Configuracion inicial de una instruccion
    task defaults;

        i_pc = 100;
        i_pc_plus4 = 104;
        i_predicted_pc = 104;

        i_rs1_data = 10;
        i_rs2_data = 20;
        i_imm = 0;

        i_rs1 = 1;
        i_rs2 = 2;
        i_rd = 3;

        i_valid = 1;
        i_predicted_taken = 0;

        i_uses_rs1 = 1;
        i_uses_rs2 = 1;

        i_reg_write = 1;
        i_mem_read = 0;
        i_mem_write = 0;
        i_mem_unsigned = 0;

        i_alu_src_imm = 0;
        i_branch = 0;

        i_alu_op = 0;
        i_funct3 = 0;

        i_result_src = 0;
        i_mem_size = 2'b10;
        i_jump = 0;

        i_forward_a = 0;
        i_forward_b = 0;

        i_ex_forward_data = 0;
        i_wb_data = 0;

    endtask

    // Preparar siguiente instruccion
    task prepare;

        @(negedge i_clk);
        defaults();

    endtask

    // Capturar resultado en EX/MEM
    task execute;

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
                o_store_data,
                o_pc_plus4,
                o_rd,
                o_valid,
                o_reg_write,
                o_mem_read,
                o_mem_write,
                o_mem_unsigned,
                o_result_src,
                o_mem_size
            } === 142'd0,
            description
        );

    endtask

    initial begin

        $dumpfile("results/ex_stage.vcd");
        $dumpvars(0, tb_ex_stage);

        defaults();

        i_rst_n = 0;
        i_valid = 0;

        #2;

        // 1. Reset
        check_bubble("Reset inicial");

        // ADD
        prepare();
        i_rst_n = 1;

        execute();

        // 2
        check(
            o_valid &&
            o_alu_result == 30,
            "ADD resultado"
        );

        // 3
        check(
            o_rd == 3 &&
            o_reg_write &&
            o_pc_plus4 == 104 &&
            o_result_src == 0,
            "ADD paquete EX/MEM"
        );

        // 4
        check(
            !o_mispredict &&
            !o_update_valid,
            "ADD sin correccion de PC"
        );

        // 5. SUB
        prepare();

        i_rs1_data = 30;
        i_rs2_data = 10;
        i_alu_op = 1;

        execute();

        check(
            o_alu_result == 20,
            "SUB resultado"
        );

        // 6. ADDI
        prepare();

        i_alu_src_imm = 1;
        i_uses_rs2 = 0;
        i_imm = 5;

        execute();

        check(
            o_alu_result == 15,
            "ADDI seleccion inmediato"
        );

        // 7. ADDI negativo
        prepare();

        i_alu_src_imm = 1;
        i_uses_rs2 = 0;
        i_imm = 32'hFFFFFFFC;

        execute();

        check(
            o_alu_result == 6,
            "ADDI inmediato negativo"
        );

        // 8. Forwarding A desde EX/MEM
        prepare();

        i_forward_a = 2'b10;
        i_ex_forward_data = 30;

        execute();

        check(
            o_alu_result == 50,
            "Forwarding A EX/MEM"
        );

        // 9. Forwarding B desde EX/MEM
        prepare();

        i_forward_b = 2'b10;
        i_ex_forward_data = 40;

        execute();

        check(
            o_alu_result == 50,
            "Forwarding B EX/MEM"
        );

        // 10. Forwarding A desde MEM/WB
        prepare();

        i_forward_a = 2'b01;
        i_wb_data = 50;

        execute();

        check(
            o_alu_result == 70,
            "Forwarding A MEM/WB"
        );

        // 11. Forwarding B desde MEM/WB
        prepare();

        i_forward_b = 2'b01;
        i_wb_data = 60;

        execute();

        check(
            o_alu_result == 70,
            "Forwarding B MEM/WB"
        );

        // 12. Forwarding simultaneo
        prepare();

        i_forward_a = 2'b10;
        i_forward_b = 2'b01;

        i_ex_forward_data = 100;
        i_wb_data = 200;

        execute();

        check(
            o_alu_result == 300,
            "Forwarding simultaneo"
        );

        // 13. LW
        prepare();

        i_rs1_data = 100;
        i_imm = 16;

        i_alu_src_imm = 1;
        i_mem_read = 1;
        i_result_src = 2'b01;
        i_uses_rs2 = 0;

        execute();

        check(
            o_alu_result == 116 &&
            o_mem_read &&
            o_reg_write &&
            o_result_src == 2'b01 &&
            o_mem_size == 2'b10,
            "LW direccion y control"
        );

        // 14. SW con forwarding
        prepare();

        i_rs1_data = 100;
        i_imm = 16;

        i_alu_src_imm = 1;
        i_mem_write = 1;
        i_reg_write = 0;

        i_forward_b = 2'b10;
        i_ex_forward_data = 50;

        execute();

        check(
            o_alu_result == 116 &&
            o_store_data == 50 &&
            o_mem_write &&
            !o_reg_write,
            "SW forwarding del dato"
        );

        // 15. LUI
        prepare();

        i_alu_op = 10;
        i_alu_src_imm = 1;
        i_imm = 32'h12345000;
        i_uses_rs1 = 0;
        i_uses_rs2 = 0;

        execute();

        check(
            o_alu_result == 32'h12345000,
            "LUI resultado"
        );

        // 16. AUIPC
        prepare();

        i_pc = 32'h00000100;
        i_pc_plus4 = 32'h00000104;
        i_predicted_pc = i_pc_plus4;

        i_imm = 32'h00001000;
        i_result_src = 2'b11;
        i_alu_src_imm = 1;

        execute();

        check(
            o_auipc_result == 32'h00001100 &&
            o_result_src == 2'b11,
            "AUIPC PC mas inmediato"
        );

        // BEQ tomado y prediccion correcta
        prepare();

        i_branch = 1;
        i_reg_write = 0;

        i_rs1_data = 20;
        i_rs2_data = 20;
        i_imm = 16;

        i_predicted_taken = 1;
        i_predicted_pc = 116;

        #1;

        // 17
        check(
            o_actual_taken &&
            o_correct_pc == 116 &&
            !o_mispredict,
            "BEQ tomado prediccion correcta"
        );

        // 18
        check(
            o_update_valid &&
            o_update_pc == 100,
            "BEQ actualizacion BHT"
        );

        // 19. BEQ tomado predicho no tomado
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_rs1_data = 20;
        i_rs2_data = 20;
        i_imm = 16;

        #1;

        check(
            o_actual_taken &&
            o_mispredict &&
            o_correct_pc == 116,
            "BEQ prediccion incorrecta no tomado"
        );

        // 20. BEQ no tomado predicho tomado
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_imm = 16;

        i_predicted_taken = 1;
        i_predicted_pc = 116;

        #1;

        check(
            !o_actual_taken &&
            o_mispredict &&
            o_correct_pc == 104,
            "BEQ prediccion incorrecta tomado"
        );

        // 21. BEQ no tomado prediccion correcta
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_imm = 16;

        #1;

        check(
            !o_actual_taken &&
            !o_mispredict &&
            o_correct_pc == 104,
            "BEQ no tomado correcto"
        );

        // 22. Branch con forwarding
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_imm = 16;

        i_forward_a = 2'b10;
        i_ex_forward_data = 20;

        #1;

        check(
            o_actual_taken &&
            o_mispredict &&
            o_correct_pc == 116,
            "BEQ compara operandos actualizados"
        );

        // 23. Branch hacia atras
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_rs1_data = 20;
        i_rs2_data = 20;

        i_imm = 32'hFFFFFFF8;

        #1;

        check(
            o_actual_taken &&
            o_correct_pc == 92,
            "Branch inmediato negativo"
        );

        // 24. BLT con signo
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_funct3 = 3'b100;

        i_rs1_data = 32'hFFFFFFFF;
        i_rs2_data = 1;
        i_imm = 16;

        #1;

        check(
            o_actual_taken &&
            o_correct_pc == 116,
            "BLT comparacion con signo"
        );

        // 25. BLTU sin signo
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_funct3 = 3'b110;

        i_rs1_data = 32'hFFFFFFFF;
        i_rs2_data = 1;
        i_imm = 16;

        #1;

        check(
            !o_actual_taken &&
            o_correct_pc == 104,
            "BLTU comparacion sin signo"
        );

        // JAL prediccion correcta
        prepare();

        i_jump = 2'b01;
        i_imm = 32;
        i_result_src = 2'b10;

        i_predicted_taken = 1;
        i_predicted_pc = 132;

        #1;

        // 26
        check(
            !o_mispredict &&
            o_correct_pc == 132 &&
            !o_update_valid,
            "JAL prediccion correcta"
        );

        execute();

        // 27
        check(
            o_valid &&
            o_reg_write &&
            o_pc_plus4 == 104 &&
            o_result_src == 2'b10,
            "JAL direccion de retorno"
        );

        // 28. JAL destino incorrecto
        prepare();

        i_jump = 2'b01;
        i_imm = 32;
        i_predicted_taken = 1;
        i_predicted_pc = 120;

        #1;

        check(
            o_mispredict &&
            o_correct_pc == 132,
            "JAL compara direccion completa"
        );

        // JALR
        prepare();

        i_jump = 2'b10;
        i_alu_src_imm = 1;
        i_result_src = 2'b10;

        i_rs1_data = 200;
        i_imm = 5;

        #1;

        // 29
        check(
            o_mispredict &&
            o_correct_pc == 204,
            "JALR limpia bit cero"
        );

        // 30
        check(
            !o_update_valid,
            "JALR no actualiza BHT"
        );

        execute();

        // 31
        check(
            o_pc_plus4 == 104 &&
            o_result_src == 2'b10 &&
            o_reg_write,
            "JALR direccion de retorno"
        );

        // 32. JALR con forwarding
        prepare();

        i_jump = 2'b10;
        i_alu_src_imm = 1;

        i_forward_a = 2'b01;
        i_wb_data = 300;
        i_imm = 4;

        #1;

        check(
            o_correct_pc == 304 &&
            o_mispredict,
            "JALR con forwarding"
        );

        // 33. JALR coincide con PC+4
        prepare();

        i_jump = 2'b10;
        i_alu_src_imm = 1;
        i_rs1_data = 100;
        i_imm = 4;

        #1;

        check(
            o_correct_pc == 104 &&
            !o_mispredict,
            "JALR sin necesidad de correccion"
        );

        // 34. Branch tomado con destino PC+4
        prepare();

        i_branch = 1;
        i_reg_write = 0;
        i_rs1_data = 20;
        i_rs2_data = 20;
        i_imm = 4;

        #1;

        check(
            o_actual_taken &&
            !o_mispredict &&
            o_update_valid,
            "Branch tomado sin cambio de trayectoria"
        );

        // 35. La instruccion que corrige debe avanzar
        prepare();

        i_jump = 2'b01;
        i_imm = 32;
        i_result_src = 2'b10;

        execute();

        check(
            o_mispredict &&
            o_valid &&
            o_reg_write &&
            o_pc_plus4 == 104,
            "Mispredict no elimina instruccion actual"
        );

        // 36. Instruccion invalida
        prepare();

        i_valid = 0;
        i_branch = 1;
        i_mem_write = 1;
        i_reg_write = 1;
        i_predicted_pc = 0;

        #1;

        check(
            !o_mispredict &&
            !o_update_valid &&
            !o_actual_taken,
            "Instruccion invalida sin correccion"
        );

        execute();

        // 37
        check_bubble("Instruccion invalida genera burbuja");

        // 38. Recuperacion
        prepare();

        execute();

        check(
            o_valid &&
            o_alu_result == 30,
            "Recuperacion despues de burbuja"
        );

        // 39. Reset asincrono
        #2;

        i_rst_n = 0;

        #1;

        check_bubble("Reset asincrono EX/MEM");

        // 40
        check(
            !o_mispredict &&
            !o_update_valid,
            "Reset deshabilita correcciones"
        );

        $display("------------------------------");
        $display("TOTAL TESTS: %0d", tests);
        $display("ALL EX STAGE TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule   