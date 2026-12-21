`timescale 1ns/1ps

// Reconstructs and sign-extends the selected RV32I I/S/B/U/J immediate.
// The instruction bits are rearranged here; the control unit supplies imm_sel.
// Inputs: instruction and immediate-format selector. Output: 32-bit immediate.
module immediate_generator (
    input wire [31:0] instruction,
    input wire [2:0] imm_sel,
    output reg [31:0] immediate
);

    localparam [2:0] IMM_I = 3'b000;
    localparam [2:0] IMM_S = 3'b001;
    localparam [2:0] IMM_B = 3'b010;
    localparam [2:0] IMM_U = 3'b011;
    localparam [2:0] IMM_J = 3'b100;

    always @* begin
        case (imm_sel)
            IMM_I: immediate = {{20{instruction[31]}}, instruction[31:20]};
            IMM_S: immediate = {{20{instruction[31]}},
                                instruction[31:25], instruction[11:7]};
            // B- and J-immediates encode bit zero as zero (2-byte alignment).
            IMM_B: immediate = {{19{instruction[31]}}, instruction[31],
                                instruction[7], instruction[30:25],
                                instruction[11:8], 1'b0};
            IMM_U: immediate = {instruction[31:12], 12'b0};
            IMM_J: immediate = {{11{instruction[31]}}, instruction[31],
                                instruction[19:12], instruction[20],
                                instruction[30:21], 1'b0};
            default: immediate = 32'hxxxxxxxx;
        endcase
    end

endmodule
