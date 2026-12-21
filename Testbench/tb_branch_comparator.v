`timescale 1ns/1ps

module tb_branch_comparator;

    localparam [2:0] BR_EQ  = 3'b000;
    localparam [2:0] BR_NE  = 3'b001;
    localparam [2:0] BR_LT  = 3'b010;
    localparam [2:0] BR_GE  = 3'b011;
    localparam [2:0] BR_LTU = 3'b100;
    localparam [2:0] BR_GEU = 3'b101;

    reg [31:0] rs1_data;
    reg [31:0] rs2_data;
    reg [2:0] branch_op;
    wire branch_taken;

    branch_comparator uut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .branch_op(branch_op),
        .branch_taken(branch_taken)
    );

    initial begin
        rs1_data = 32'hFFFFFFF8; // -8 when interpreted as signed
        rs2_data = 32'd2;
        branch_op = BR_EQ;

        #1;
        $display("EQ:  rs1=0x%08h rs2=0x%08h branch_taken=%b expected=0",
                 rs1_data, rs2_data, branch_taken);

        branch_op = BR_NE;
        #1;
        $display("NE:  rs1=0x%08h rs2=0x%08h branch_taken=%b expected=1",
                 rs1_data, rs2_data, branch_taken);

        branch_op = BR_LT;
        #1;
        $display("LT:  rs1=-8 rs2=2 branch_taken=%b expected=1",
                 branch_taken);

        branch_op = BR_GE;
        #1;
        $display("GE:  rs1=-8 rs2=2 branch_taken=%b expected=0",
                 branch_taken);

        branch_op = BR_LTU;
        #1;
        $display("LTU: rs1=0x%08h rs2=0x%08h branch_taken=%b expected=0",
                 rs1_data, rs2_data, branch_taken);

        branch_op = BR_GEU;
        #1;
        $display("GEU: rs1=0x%08h rs2=0x%08h branch_taken=%b expected=1",
                 rs1_data, rs2_data, branch_taken);

        rs1_data = 32'd2;
        rs2_data = 32'd2;

        branch_op = BR_EQ;
        #1;
        $display("EQ:  rs1=2 rs2=2 branch_taken=%b expected=1",
                 branch_taken);

        branch_op = BR_NE;
        #1;
        $display("NE:  rs1=2 rs2=2 branch_taken=%b expected=0",
                 branch_taken);

        $finish;
    end

endmodule
