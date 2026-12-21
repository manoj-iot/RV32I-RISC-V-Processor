`timescale 1ns/1ps

module tb_alu;

    localparam [3:0] ALU_ADD    = 4'd0;
    localparam [3:0] ALU_SUB    = 4'd1;
    localparam [3:0] ALU_SLL    = 4'd2;
    localparam [3:0] ALU_SLT    = 4'd3;
    localparam [3:0] ALU_SLTU   = 4'd4;
    localparam [3:0] ALU_XOR    = 4'd5;
    localparam [3:0] ALU_SRL    = 4'd6;
    localparam [3:0] ALU_SRA    = 4'd7;
    localparam [3:0] ALU_OR     = 4'd8;
    localparam [3:0] ALU_AND    = 4'd9;
    localparam [3:0] ALU_PASS_B = 4'd10;

    // Reuse these operands for every operation: A is -8 in 32-bit two's complement.
    localparam [31:0] TEST_A = 32'hFFFFFFF8;
    localparam [31:0] TEST_B = 32'd2;

    reg [31:0] alu_a;
    reg [31:0] alu_b;
    reg [3:0] alu_op;
    wire [31:0] alu_result;

    alu uut (
        .alu_a(alu_a),
        .alu_b(alu_b),
        .alu_op(alu_op),
        .alu_result(alu_result)
    );

    task show_result;
        input [3:0] test_op;
        input [31:0] expected_result;
        begin
            alu_op = test_op;
            alu_a = TEST_A;
            alu_b = TEST_B;
            #1;
            $display("op=%b A=%0d (0x%08h) B=%0d result=0x%08h expected=0x%08h",
                     alu_op, $signed(alu_a), alu_a, alu_b, alu_result,
                     expected_result);
        end
    endtask

    initial begin
        alu_a = 32'b0;
        alu_b = 32'b0;
        alu_op = ALU_ADD;

        show_result(ALU_ADD,    32'hFFFFFFFA);
        show_result(ALU_SUB,    32'hFFFFFFF6);
        show_result(ALU_SLL,    32'hFFFFFFE0);
        show_result(ALU_SLT,    32'h00000001);
        show_result(ALU_SLTU,   32'h00000000);
        show_result(ALU_XOR,    32'hFFFFFFFA);
        show_result(ALU_SRL,    32'h3FFFFFFE);
        show_result(ALU_SRA,    32'hFFFFFFFE);
        show_result(ALU_OR,     32'hFFFFFFFA);
        show_result(ALU_AND,    32'h00000000);
        show_result(ALU_PASS_B, 32'h00000002);

        $finish;
    end

endmodule
