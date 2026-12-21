`timescale 1ns/1ps

// Decodes RV32I instruction fields into datapath controls.
// opcode selects the instruction family; funct3 and funct7 refine operations.
// Unsupported encodings disable writes and are reported on unsupported_instr.
// instruction is the input word; the remaining ports drive the datapath blocks.
module control_unit (
    input wire [31:0] instruction,
    output reg [1:0] alu_src_a,
    output reg alu_src_b,
    output reg [3:0] alu_op,
    output reg [2:0] imm_sel,
    output reg [2:0] branch_op,
    output reg mem_read,
    output reg mem_write,
    output reg [1:0] mem_width,
    output reg load_ext,
    output reg reg_write,
    output reg [1:0] wb_select,
    output reg [1:0] next_pc,
    output reg unsupported_instr
);

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;

    // These fields have fixed positions in the RISC-V instruction formats.
    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    // These encodings are the shared interfaces to the other datapath blocks.
    localparam [1:0] A_RS1  = 2'b00;
    localparam [1:0] A_PC   = 2'b01;
    localparam [1:0] A_ZERO = 2'b10;

    localparam B_RS2 = 1'b0;
    localparam B_IMM = 1'b1;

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

    localparam [2:0] IMM_I = 3'b000;
    localparam [2:0] IMM_S = 3'b001;
    localparam [2:0] IMM_B = 3'b010;
    localparam [2:0] IMM_U = 3'b011;
    localparam [2:0] IMM_J = 3'b100;

    localparam [2:0] BR_EQ  = 3'b000;
    localparam [2:0] BR_NE  = 3'b001;
    localparam [2:0] BR_LT  = 3'b010;
    localparam [2:0] BR_GE  = 3'b011;
    localparam [2:0] BR_LTU = 3'b100;
    localparam [2:0] BR_GEU = 3'b101;

    localparam [1:0] WIDTH_B = 2'b00;
    localparam [1:0] WIDTH_H = 2'b01;
    localparam [1:0] WIDTH_W = 2'b10;

    localparam LOAD_SIGNED   = 1'b0;
    localparam LOAD_UNSIGNED = 1'b1;

    localparam [1:0] WB_ALU = 2'b00;
    localparam [1:0] WB_MEM = 2'b01;
    localparam [1:0] WB_PC4 = 2'b10;

    localparam [1:0] PC_SEQ    = 2'b00;
    localparam [1:0] PC_BRANCH = 2'b01;
    localparam [1:0] PC_JAL    = 2'b10;
    localparam [1:0] PC_JALR   = 2'b11;

    always @* begin
        // Safe defaults: no writes, and continue to the next instruction.
        alu_src_a = A_RS1;
        alu_src_b = B_RS2;
        alu_op = ALU_ADD;
        imm_sel = IMM_I;
        branch_op = BR_EQ;
        mem_read = 1'b0;
        mem_write = 1'b0;
        mem_width = WIDTH_W;
        load_ext = LOAD_SIGNED;
        reg_write = 1'b0;
        wb_select = WB_ALU;
        next_pc = PC_SEQ;
        unsupported_instr = 1'b0;

        case (opcode)
            // OP: R-type operations use funct3, with funct7 distinguishing
            // ADD/SUB and SRL/SRA where required.
            7'b0110011: begin
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_ADD;
                            reg_write = 1'b1;
                        end else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SUB;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLL;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b010: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLT;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b011: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLTU;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b100: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_XOR;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SRL;
                            reg_write = 1'b1;
                        end else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SRA;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b110: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_OR;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b111: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_AND;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                endcase
            end

            // OP-IMM: immediate ALU operations; shift funct7 selects SRLI/SRAI.
            7'b0010011: begin
                alu_src_b = B_IMM;
                case (funct3)
                    3'b000: begin
                        alu_op = ALU_ADD;
                        reg_write = 1'b1;
                    end
                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLL;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b010: begin
                        alu_op = ALU_SLT;
                        reg_write = 1'b1;
                    end
                    3'b011: begin
                        alu_op = ALU_SLTU;
                        reg_write = 1'b1;
                    end
                    3'b100: begin
                        alu_op = ALU_XOR;
                        reg_write = 1'b1;
                    end
                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SRL;
                            reg_write = 1'b1;
                        end else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SRA;
                            reg_write = 1'b1;
                        end else begin
                            unsupported_instr = 1'b1;
                        end
                    end
                    3'b110: begin
                        alu_op = ALU_OR;
                        reg_write = 1'b1;
                    end
                    3'b111: begin
                        alu_op = ALU_AND;
                        reg_write = 1'b1;
                    end
                endcase
            end

            // Loads calculate an address with rs1 + I-immediate.
            7'b0000011: begin
                alu_src_b = B_IMM;
                case (funct3)
                    3'b000, 3'b100: begin
                        mem_width = WIDTH_B;
                        load_ext = (funct3 == 3'b100)
                                 ? LOAD_UNSIGNED : LOAD_SIGNED;
                        mem_read = 1'b1;
                        reg_write = 1'b1;
                        wb_select = WB_MEM;
                    end
                    3'b001, 3'b101: begin
                        mem_width = WIDTH_H;
                        load_ext = (funct3 == 3'b101)
                                 ? LOAD_UNSIGNED : LOAD_SIGNED;
                        mem_read = 1'b1;
                        reg_write = 1'b1;
                        wb_select = WB_MEM;
                    end
                    3'b010: begin
                        mem_width = WIDTH_W;
                        mem_read = 1'b1;
                        reg_write = 1'b1;
                        wb_select = WB_MEM;
                    end
                    default: unsupported_instr = 1'b1;
                endcase
            end

            // Stores calculate an address with rs1 + S-immediate.
            7'b0100011: begin
                alu_src_b = B_IMM;
                imm_sel = IMM_S;
                case (funct3)
                    3'b000: begin
                        mem_width = WIDTH_B;
                        mem_write = 1'b1;
                    end
                    3'b001: begin
                        mem_width = WIDTH_H;
                        mem_write = 1'b1;
                    end
                    3'b010: begin
                        mem_width = WIDTH_W;
                        mem_write = 1'b1;
                    end
                    default: unsupported_instr = 1'b1;
                endcase
            end

            // The branch comparator decides whether the selected target is taken.
            7'b1100011: begin
                imm_sel = IMM_B;
                next_pc = PC_BRANCH;
                case (funct3)
                    3'b000: branch_op = BR_EQ;
                    3'b001: branch_op = BR_NE;
                    3'b100: branch_op = BR_LT;
                    3'b101: branch_op = BR_GE;
                    3'b110: branch_op = BR_LTU;
                    3'b111: branch_op = BR_GEU;
                    default: begin
                        next_pc = PC_SEQ;
                        unsupported_instr = 1'b1;
                    end
                endcase
            end

            // Jumps write PC+4 to rd; the ALU calculates the target.
            7'b1101111: begin
                alu_src_a = A_PC;
                alu_src_b = B_IMM;
                alu_op = ALU_ADD;
                imm_sel = IMM_J;
                reg_write = 1'b1;
                wb_select = WB_PC4;
                next_pc = PC_JAL;
            end

            // JALR target is rs1 + I-immediate; the PC block clears bit 0.
            7'b1100111: begin
                if (funct3 == 3'b000) begin
                    alu_src_b = B_IMM;
                    imm_sel = IMM_I;
                    reg_write = 1'b1;
                    wb_select = WB_PC4;
                    next_pc = PC_JALR;
                end else begin
                    unsupported_instr = 1'b1;
                end
            end

            // LUI writes the U-immediate; AUIPC adds it to the current PC.
            7'b0110111: begin
                alu_src_a = A_ZERO;
                alu_src_b = B_IMM;
                alu_op = ALU_PASS_B;
                imm_sel = IMM_U;
                reg_write = 1'b1;
            end

            7'b0010111: begin
                alu_src_a = A_PC;
                alu_src_b = B_IMM;
                imm_sel = IMM_U;
                reg_write = 1'b1;
            end

            // Base FENCE is treated as a no-op; SYSTEM/trap handling is deferred.
             7'b0001111: begin
                if (funct3 != 3'b000)
                    unsupported_instr = 1'b1;
            end

            7'b1110011: unsupported_instr = 1'b1;

            default: unsupported_instr = 1'b1;
        endcase
    end

endmodule
