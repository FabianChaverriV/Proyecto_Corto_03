`timescale 1ns/1ps

module tb_data_memory;

    logic i_clk;
    logic i_rst_n;
    logic i_valid;
    logic i_read;
    logic i_write;
    logic i_unsigned;

    logic [1:0] i_size;

    logic [31:0] i_addr;
    logic [31:0] i_wdata;
    logic [31:0] o_rdata;

    logic o_access_ok;

    data_memory dut (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_valid(i_valid),
        .i_read(i_read),
        .i_write(i_write),
        .i_unsigned(i_unsigned),
        .i_size(i_size),
        .i_addr(i_addr),
        .i_wdata(i_wdata),
        .o_rdata(o_rdata),
        .o_access_ok(o_access_ok)
    );

    initial i_clk = 0;
    always #5 i_clk = ~i_clk;

    // Tarea para escribir datos
    task store(
        input logic [31:0] address,
        input logic [1:0] size,
        input logic [31:0] data,
        input logic expected_ok
    );

        @(negedge i_clk);

        i_valid = 1;
        i_read = 0;
        i_write = 1;
        i_addr = address;
        i_size = size;
        i_wdata = data;

        #1;

        if (o_access_ok !== expected_ok)
            $fatal(1,
                "FAIL STORE: addr=%h access_ok=%b",
                address, o_access_ok);

        @(posedge i_clk);
        #1;

        i_write = 0;

        $display(
            "PASS STORE: addr=%h data=%h ok=%b",
            address, data, expected_ok);

    endtask

    // Tarea para leer datos
    task load(
        input logic [31:0] address,
        input logic [1:0] size,
        input logic unsigned_load,
        input logic [31:0] expected,
        input logic expected_ok
    );

        @(negedge i_clk);

        i_valid = 1;
        i_read = 1;
        i_write = 0;
        i_addr = address;
        i_size = size;
        i_unsigned = unsigned_load;

        #1;

        if (o_rdata !== expected ||
            o_access_ok !== expected_ok)

            $fatal(1,
                "FAIL LOAD: addr=%h esperado=%h obtenido=%h ok=%b",
                address, expected, o_rdata, o_access_ok);

        $display(
            "PASS LOAD: addr=%h data=%h ok=%b",
            address, o_rdata, o_access_ok);

        i_read = 0;

    endtask

    initial begin

        $dumpfile("results/data_memory.vcd");
        $dumpvars(0, tb_data_memory);

        i_rst_n = 0;
        i_valid = 0;
        i_read = 0;
        i_write = 0;
        i_unsigned = 0;
        i_size = 0;
        i_addr = 0;
        i_wdata = 0;

        // Inicializacion para simulacion
        for (int i = 0; i < 4096; i++) begin
            dut.memory[i] = 8'd0;
        end

        #12;
        i_rst_n = 1;

        // SW y LW
        store(0, 2'b10, 32'h12345678, 1);
        load(0, 2'b10, 0, 32'h12345678, 1);

        // Comprobar Little Endian
        load(0, 2'b00, 1, 32'h00000078, 1);
        load(1, 2'b00, 1, 32'h00000056, 1);
        load(2, 2'b00, 1, 32'h00000034, 1);
        load(3, 2'b00, 1, 32'h00000012, 1);

        // Lectura de halfwords
        load(0, 2'b01, 1, 32'h00005678, 1);
        load(2, 2'b01, 1, 32'h00001234, 1);

        // SB: modificar solamente un byte
        store(1, 2'b00, 32'hFFFFFFFF, 1);
        load(0, 2'b10, 0, 32'h1234FF78, 1);

        // LB y LBU
        load(1, 2'b00, 0, 32'hFFFFFFFF, 1);
        load(1, 2'b00, 1, 32'h000000FF, 1);

        // SH: modificar solamente dos bytes
        store(2, 2'b01, 32'h00008001, 1);
        load(0, 2'b10, 0, 32'h8001FF78, 1);

        // LH y LHU
        load(2, 2'b01, 0, 32'hFFFF8001, 1);
        load(2, 2'b01, 1, 32'h00008001, 1);

        // Limite superior de la memoria
        store(4092, 2'b10, 32'hAABBCCDD, 1);
        load(4092, 2'b10, 0, 32'hAABBCCDD, 1);

        load(4094, 2'b01, 1, 32'h0000AABB, 1);
        load(4095, 2'b00, 1, 32'h000000AA, 1);

        // Lecturas desalineadas
        load(1, 2'b01, 0, 32'd0, 0);
        load(2, 2'b10, 0, 32'd0, 0);

        // Escrituras desalineadas
        store(1, 2'b01, 32'hFFFFFFFF, 0);
        store(2, 2'b10, 32'hFFFFFFFF, 0);

        // Verificar que no modificaron la memoria
        load(0, 2'b10, 0, 32'h8001FF78, 1);

        // Direcciones fuera de rango
        load(4096, 2'b00, 0, 32'd0, 0);
        load(32'hFFFFFFFF, 2'b10, 0, 32'd0, 0);

        store(4096, 2'b10, 32'hFFFFFFFF, 0);

        // Acceso que excede el limite
        load(4095, 2'b01, 0, 32'd0, 0);
        store(4094, 2'b10, 32'hFFFFFFFF, 0);

        // Verificar que el limite no fue modificado
        load(4092, 2'b10, 0, 32'hAABBCCDD, 1);

        // Tamano invalido
        load(0, 2'b11, 0, 32'd0, 0);
        store(0, 2'b11, 32'hFFFFFFFF, 0);

        // Lectura y escritura simultaneas
        @(negedge i_clk);

        i_valid = 1;
        i_read = 1;
        i_write = 1;
        i_addr = 0;
        i_size = 2'b10;
        i_wdata = 32'hFFFFFFFF;

        #1;

        if (o_access_ok !== 0 || o_rdata !== 0)
            $fatal(1, "FAIL: simultaneous read/write");

        @(posedge i_clk);
        #1;

        i_read = 0;
        i_write = 0;

        $display("PASS: simultaneous read/write rejected");

        // Instruccion invalida
        @(negedge i_clk);

        i_valid = 0;
        i_write = 1;
        i_addr = 0;
        i_size = 2'b10;
        i_wdata = 32'hFFFFFFFF;

        @(posedge i_clk);
        #1;

        i_write = 0;

        load(0, 2'b10, 0, 32'h8001FF78, 1);

        // Reset: impedir escritura sin borrar memoria
        @(negedge i_clk);

        i_rst_n = 0;
        i_valid = 1;
        i_write = 1;
        i_addr = 0;
        i_size = 2'b10;
        i_wdata = 32'hFFFFFFFF;

        #1;

        if (o_access_ok !== 0)
            $fatal(1, "FAIL: access during reset");

        @(posedge i_clk);
        #1;

        i_write = 0;
        i_rst_n = 1;

        // Comprobar conservacion de datos
        load(0, 2'b10, 0, 32'h8001FF78, 1);

        // Sin operacion de memoria
        i_read = 0;
        i_write = 0;

        #1;

        if (o_access_ok !== 1 || o_rdata !== 0)
            $fatal(1, "FAIL: idle memory");

        $display("PASS: idle memory");

        $display("------------------------------");
        $display("ALL DATA MEMORY TESTS PASSED");
        $display("------------------------------");

        $finish;

    end

endmodule