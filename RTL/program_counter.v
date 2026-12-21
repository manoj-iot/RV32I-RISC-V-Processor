`timescale 1ns/1ps

// Holds the current instruction address and selects the next sequential,
// branch, JAL, or JALR address. Branch and jump targets are combinational.
// Inputs: clk/reset, next-PC controls, branch immediate/result and ALU target.
// Outputs: current pc and pc_plus4, which is also the jump link value.
module program_counter #(
    parameter [31:0] RESET_ADDR = 32'h00000000
) (
    input wire clk,
    input wire reset,
    input wire [1:0] next_pc_sel,
    input wire branch_taken,
    input wire [31:0] imm_b,
    input wire [31:0] alu_result,
    output reg [31:0] pc,
    output wire [31:0] pc_plus4
);

    localparam [1:0] NEXT_PC_SEQ    = 2'b00;
    localparam [1:0] NEXT_PC_BRANCH = 2'b01;
    localparam [1:0] NEXT_PC_JAL    = 2'b10;
    localparam [1:0] NEXT_PC_JALR   = 2'b11;

    wire [31:0] branch_target;
    reg [31:0] next_pc;

    assign pc_plus4 = pc + 32'd4;
    assign branch_target = pc + imm_b;

    always @* begin
        next_pc = pc_plus4;

        case (next_pc_sel)
            NEXT_PC_SEQ: begin
                next_pc = pc_plus4;
            end
            NEXT_PC_BRANCH: begin
                if (branch_taken)
                    next_pc = branch_target;
                else
                    next_pc = pc_plus4;
            end
            NEXT_PC_JAL: begin
                next_pc = alu_result;
            end
            NEXT_PC_JALR: begin
                next_pc = alu_result & 32'hFFFFFFFE;
            end
            default: begin
                next_pc = 32'hxxxxxxxx;
            end
        endcase
    end

    always @(posedge clk) begin
        if (reset)
            pc <= RESET_ADDR;
        else
            pc <= next_pc;
    end

endmodule
