`timescale 1ns/1ps

module tb_control_unit;

    reg [31:0] instruction;
    wire [1:0] alu_src_a;
    wire alu_src_b;
    wire [3:0] alu_op;
    wire [2:0] imm_sel;
    wire [2:0] branch_op;
    wire mem_read;
    wire mem_write;
    wire [1:0] mem_width;
    wire load_ext;
    wire reg_write;
    wire [1:0] wb_select;
    wire [1:0] next_pc;
    wire unsupported_instr;

    control_unit uut (
        .instruction(instruction),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_op(alu_op),
        .imm_sel(imm_sel),
        .branch_op(branch_op),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_width(mem_width),
        .load_ext(load_ext),
        .reg_write(reg_write),
        .wb_select(wb_select),
        .next_pc(next_pc),
        .unsupported_instr(unsupported_instr)
    );

    task show_controls;
        input [31:0] test_instruction;
        begin
            instruction = test_instruction;
            #1;
            $display("instr=%08h | A=%b B=%b ALU=%b IMM=%b BR=%b MEMR=%b MEMW=%b WIDTH=%b EXT=%b REGW=%b WB=%b NPC=%b UNSUP=%b",
                     instruction, alu_src_a, alu_src_b, alu_op, imm_sel,
                     branch_op, mem_read, mem_write, mem_width, load_ext,
                     reg_write, wb_select, next_pc, unsupported_instr);
        end
    endtask

    initial begin
        instruction = 32'b0;

        $display("ADDI x1, x0, 10");
        show_controls(32'h00A00093);

        $display("ADD x3, x1, x2");
        show_controls(32'h002081B3);

        $display("SUB x4, x1, x2");
        show_controls(32'h40208233);

        $display("Unsupported R-type funct7 encoding");
        show_controls(32'h022081B3);

        $display("LW x5, 0(x1)");
        show_controls(32'h0000A283);

        $display("Unsupported load funct3 encoding");
        show_controls(32'h0000B283);

        $display("SW x2, 4(x1)");
        show_controls(32'h0020A223);

        $display("BEQ x1, x2, 8");
        show_controls(32'h00208463);

        $display("JAL x1, 8");
        show_controls(32'h008000EF);

        $display("JALR x1, 0(x2)");
        show_controls(32'h000100E7);

        $display("LUI x1, 0xABCDE");
        show_controls(32'hABCDE0B7);

        $display("AUIPC x1, 0xABCDE");
        show_controls(32'hABCDE097);

        $display("FENCE (treated as a no-op)");
        show_controls(32'h0000000F);

        $display("ECALL (trap handling not implemented)");
        show_controls(32'h00000073);

        $display("Unsupported/illegal instruction");
        show_controls(32'hFFFFFFFF);

        $finish;
    end

endmodule
