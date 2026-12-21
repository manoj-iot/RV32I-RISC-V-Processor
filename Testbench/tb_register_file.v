`timescale 1ns/1ps

module tb_register_file;

    reg clk;
    reg reg_write;
    reg [4:0] rs1_addr;
    reg [4:0] rs2_addr;
    reg [4:0] rd_addr;
    reg [31:0] rd_data;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    register_file uut (
        .clk(clk),
        .reg_write(reg_write),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    always #5 clk = ~clk;

    task display_reads;
        begin
            #1;//task may contain delay 
            $display("rs1_addr=x%0d rs1_data=0x%08h, rs2_addr=x%0d rs2_data=0x%08h",
                     rs1_addr, rs1_data, rs2_addr, rs2_data);
        end
    endtask

    task wait_for_clock;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        clk = 1'b0;
        reg_write = 1'b0;
        rs1_addr = 5'd0;
        rs2_addr = 5'd0;
        rd_addr = 5'd0;
        rd_data = 32'b0;

        display_reads;

        reg_write = 1'b1;
        rd_addr = 5'd5;
        rd_data = 32'h12345678;
        wait_for_clock;
        rs1_addr = 5'd5;
        rs2_addr = 5'd0;
        display_reads;

        rd_data = 32'hA5A5A5A5;
        display_reads;
        wait_for_clock;
        display_reads;

        rd_addr = 5'd9;
        rd_data = 32'hCAFEBABE;
        wait_for_clock;
        rs1_addr = 5'd5;
        rs2_addr = 5'd9;
        display_reads;

        rs1_addr = 5'd9;
        rs2_addr = 5'd5;
        display_reads;

        reg_write = 1'b0;
        rd_addr = 5'd5;
        rd_data = 32'hDEADBEEF;
        wait_for_clock;
        display_reads;

        reg_write = 1'b1;
        rd_addr = 5'd0;
        rd_data = 32'hFFFFFFFF;
        wait_for_clock;
        rs1_addr = 5'd0;
        rs2_addr = 5'd5;
        display_reads;

        rs1_addr = 5'd9;
        rs2_addr = 5'd0;
        display_reads;

        $finish;
    end

endmodule
