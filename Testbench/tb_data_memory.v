`timescale 1ns/1ps

module tb_data_memory;

    localparam [1:0] WIDTH_B = 2'b00;
    localparam [1:0] WIDTH_H = 2'b01;
    localparam [1:0] WIDTH_W = 2'b10;

    localparam LOAD_SIGNED   = 1'b0;
    localparam LOAD_UNSIGNED = 1'b1;

    reg clk;
    reg mem_read;
    reg mem_write;
    reg [1:0] mem_width;
    reg load_ext;
    reg [31:0] addr;
    reg [31:0] write_data;
    wire [31:0] read_data;

    data_memory uut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_width(mem_width),
        .load_ext(load_ext),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        mem_width = WIDTH_W;
        load_ext = LOAD_SIGNED;
        addr = 32'h00010000;
        write_data = 32'b0;

        // Store bytes 01, 7F, F1, 80 at increasing addresses.
        mem_write = 1'b1;
        write_data = 32'h80F17F01;
        @(posedge clk);
        #1;
        mem_write = 1'b0;

        mem_read = 1'b1;
        mem_width = WIDTH_B;
        addr = 32'h00010003;
        load_ext = LOAD_SIGNED;
        #1;
        $display("LB:  addr=0x%08h result=0x%08h expected=0xFFFFFF80",
                 addr, read_data);

        load_ext = LOAD_UNSIGNED;
        #1;
        $display("LBU: addr=0x%08h result=0x%08h expected=0x00000080",
                 addr, read_data);

        mem_width = WIDTH_H;
        addr = 32'h00010002;
        load_ext = LOAD_SIGNED;
        #1;
        $display("LH:  addr=0x%08h result=0x%08h expected=0xFFFF80F1",
                 addr, read_data);

        load_ext = LOAD_UNSIGNED;
        #1;
        $display("LHU: addr=0x%08h result=0x%08h expected=0x000080F1",
                 addr, read_data);

        mem_width = WIDTH_W;
        addr = 32'h00010000;
        #1;
        $display("LW:  addr=0x%08h result=0x%08h expected=0x80F17F01",
                 addr, read_data);

        // Replace the byte at address 0x00010001.
        mem_read = 1'b0;
        mem_write = 1'b1;
        mem_width = WIDTH_B;
        addr = 32'h00010001;
        write_data = 32'h000000AA;
        @(posedge clk);
        #1;

        mem_write = 1'b0;
        mem_read = 1'b1;
        mem_width = WIDTH_W;
        addr = 32'h00010000;
        #1;
        $display("After SB, LW: result=0x%08h expected=0x80F1AA01",
                 read_data);

        // Replace the halfword at address 0x00010002.
        mem_read = 1'b0;
        mem_write = 1'b1;
        mem_width = WIDTH_H;
        addr = 32'h00010002;
        write_data = 32'h00001234;
        @(posedge clk);
        #1;

        mem_write = 1'b0;
        mem_read = 1'b1;
        mem_width = WIDTH_W;
        addr = 32'h00010000;
        #1;
        $display("After SH, LW: result=0x%08h expected=0x1234AA01",
                 read_data);

        addr = 32'h00020000;
        #1;
        $display("Unmapped LW: result=0x%08h expected=0x00000000",
                 read_data);

        $finish;
    end

endmodule
