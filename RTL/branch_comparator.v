`timescale 1ns/1ps

// Evaluates the six RV32I branch conditions from the register-file operands.
// branch_taken feeds the PC's branch next-address selection.
// Inputs: rs1_data, rs2_data, and branch_op. Output: one-bit branch_taken.
module branch_comparator (
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [2:0] branch_op,
    output reg branch_taken
);

    // These comparison codes match the branch_op output of control_unit.v.
    localparam [2:0] BR_EQ  = 3'b000;
    localparam [2:0] BR_NE  = 3'b001;
    localparam [2:0] BR_LT  = 3'b010;
    localparam [2:0] BR_GE  = 3'b011;
    localparam [2:0] BR_LTU = 3'b100;
    localparam [2:0] BR_GEU = 3'b101;

    always @* begin
        case (branch_op)
            BR_EQ:  branch_taken = (rs1_data == rs2_data);
            BR_NE:  branch_taken = (rs1_data != rs2_data);
            BR_LT:  branch_taken = ($signed(rs1_data) < $signed(rs2_data));
            BR_GE:  branch_taken = ($signed(rs1_data) >= $signed(rs2_data));
            BR_LTU: branch_taken = (rs1_data < rs2_data);
            BR_GEU: branch_taken = (rs1_data >= rs2_data);
            default: branch_taken = 1'bx;
        endcase
    end

endmodule
