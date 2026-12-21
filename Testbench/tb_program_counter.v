`timescale 1ns/1ps

module tb_program_counter;

    localparam [1:0] NEXT_PC_SEQ    = 2'b00;
    localparam [1:0] NEXT_PC_BRANCH = 2'b01;
    localparam [1:0] NEXT_PC_JAL    = 2'b10;
    localparam [1:0] NEXT_PC_JALR   = 2'b11;

    reg clk;
    reg reset;
    reg [1:0] next_pc_sel;
    reg branch_taken;
    reg [31:0] imm_b;
    reg [31:0] alu_result;
    wire [31:0] pc;
    wire [31:0] pc_plus4;
    integer errors;//used for counting the failed tests... 
    program_counter uut (
        .clk(clk),
        .reset(reset),
        .next_pc_sel(next_pc_sel),
        .branch_taken(branch_taken),
        .imm_b(imm_b),
        .alu_result(alu_result),
        .pc(pc),
        .pc_plus4(pc_plus4)
    );//port mapping is used we can use direct mapping but that is prone to errors and not recommended for large modules


    always #5 clk = ~clk;//clock signal generation with a period of 10 time units (5 time units high, 5 time units low)

    task check_pc;
        input [31:0] expected_pc;
        begin
            if (pc !== expected_pc) begin
                $display("FAIL: expected PC 0x%08h, got 0x%08h",
                         expected_pc, pc);
                errors = errors + 1;
            end else begin
                $display("PASS: PC = 0x%08h", pc);
            end
        end
    endtask//ONLY FOR DEBUGGING PURPOSES, NOT FOR SYNTHESIS

    task check_pc_plus4;
        input [31:0] expected_pc_plus4;
        begin
            if (pc_plus4 !== expected_pc_plus4) begin
                $display("FAIL: expected PC+4 0x%08h, got 0x%08h",
                         expected_pc_plus4, pc_plus4);
                errors = errors + 1;
            end else begin
                $display("PASS: PC+4 = 0x%08h", pc_plus4);
            end
        end
    endtask// for pc_plus4 checking, not for synthesis

    task wait_for_clock;
        begin
            @(posedge clk);
            #1;
        end
    endtask//wait for clock edge and add a small delay to ensure stable signal values

    initial begin//actual testbench logic starts here
    
        clk = 1'b0;
        reset = 1'b1;
        next_pc_sel = NEXT_PC_SEQ;// the mux logic is 00 
        branch_taken = 1'b0;
        imm_b = 32'h00000000;
        alu_result = 32'h00000000;
        errors = 0;

        wait_for_clock;
        check_pc(32'h00000000);
        check_pc_plus4(32'h00000004);
//still ther is error at the pc  and pc+4 as the reset is high and the pc should be at the reset address which is 0x00000000 and pc+4 should be 0x00000004
        reset = 1'b0;   //reset low to allow the program counter to start incrementing
        wait_for_clock;
        check_pc(32'h00000004);
        check_pc_plus4(32'h00000008);

        wait_for_clock;
        check_pc(32'h00000008);

        next_pc_sel = NEXT_PC_BRANCH;// the mux logic is 01 for branch
        imm_b = 32'h00000020;
        branch_taken = 1'b0;
        wait_for_clock;
        check_pc(32'h0000000C);

        branch_taken = 1'b1;
        wait_for_clock;
        check_pc(32'h0000002C);

        next_pc_sel = NEXT_PC_JAL;
        alu_result = 32'h00000100;
        wait_for_clock;
        check_pc(32'h00000100);

        next_pc_sel = NEXT_PC_JALR;
        alu_result = 32'h00000105;
        wait_for_clock;
        check_pc(32'h00000104);

        reset = 1'b1;
        alu_result = 32'h00000200;
        #1;
        check_pc(32'h00000104);
        wait_for_clock;
        check_pc(32'h00000000);

        reset = 1'b0;
        next_pc_sel = NEXT_PC_SEQ;
        wait_for_clock;
        check_pc(32'h00000004);

        if (errors == 0)
            $display("All program counter tests passed.");
        else
            $display("Program counter test failed with %0d error(s).", errors);

        $finish;
    end

endmodule
