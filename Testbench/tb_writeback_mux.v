`timescale 1ns/1ps

module tb_writeback_mux;

    localparam [1:0] WB_ALU = 2'b00;
    localparam [1:0] WB_MEM = 2'b01;
    localparam [1:0] WB_PC4 = 2'b10;
    localparam [1:0] WB_INVALID = 2'b11;

    reg [31:0] alu_result;
    reg [31:0] memory_data;
    reg [31:0] pc_plus4;
    reg [1:0] wb_select;
    wire [31:0] writeback_data;

    writeback_mux uut (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus4(pc_plus4),
        .wb_select(wb_select),
        .writeback_data(writeback_data)
    );

    initial begin
        alu_result = 32'h11111111;
        memory_data = 32'h22222222;
        pc_plus4 = 32'h33333333;
        wb_select = WB_ALU;

        #1;
        $display("ALU:  select=%b result=0x%08h expected=0x11111111",
                 wb_select, writeback_data);

        wb_select = WB_MEM;
        #1;
        $display("MEM:  select=%b result=0x%08h expected=0x22222222",
                 wb_select, writeback_data);

        wb_select = WB_PC4;
        #1;
        $display("PC+4: select=%b result=0x%08h expected=0x33333333",
                 wb_select, writeback_data);

        wb_select = WB_INVALID;
        #1;
        $display("Invalid select=%b result=0x%08h expected=0x00000000",
                 wb_select, writeback_data);

        $finish;
    end

endmodule
