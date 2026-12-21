`timescale 1ns/1ps

// Single-cycle RV32I datapath integration.
// debug_pc and debug_instruction expose the current fetch stage for simulation.
// clk/reset are the processor clock and synchronous reset; unsupported_instr
// indicates that the current instruction is not implemented.
module riscv_top #(
    parameter IMEM_FILE = "Program/risc_v_test.hex"
) (
    input wire clk,
    input wire reset,
    output wire [31:0] debug_pc,
    output wire [31:0] debug_instruction,
    output wire unsupported_instr
);

    wire [31:0] pc_plus4;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] immediate;
    wire [31:0] alu_result;
    wire [31:0] memory_data;
    wire [31:0] writeback_data;
    reg [31:0] alu_a;
    reg [31:0] alu_b;
    wire branch_taken;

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

    // The control unit selects RS1/PC/zero for A and RS2/immediate for B.
    always @* begin
        if (alu_src_a == 2'b00)
            alu_a = rs1_data;
        else if (alu_src_a == 2'b01)
            alu_a = debug_pc;
        else
            alu_a = 32'b0;

        if (alu_src_b == 1'b0)
            alu_b = rs2_data;
        else
            alu_b = immediate;
    end

    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .next_pc_sel(next_pc),
        .branch_taken(branch_taken),
        .imm_b(immediate),
        .alu_result(alu_result),
        .pc(debug_pc),
        .pc_plus4(pc_plus4)
    );

    instruction_memory #(
        .INIT_FILE(IMEM_FILE)
    ) instruction_memory_unit (
        .addr(debug_pc),
        .instr(debug_instruction)
    );

    control_unit control_unit (
        .instruction(debug_instruction),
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

    register_file register_file_unit (
        .clk(clk),
        .reg_write(reg_write && !reset),
        .rs1_addr(debug_instruction[19:15]),
        .rs2_addr(debug_instruction[24:20]),
        .rd_addr(debug_instruction[11:7]),
        .rd_data(writeback_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    immediate_generator immediate_generator_unit (
        .instruction(debug_instruction),
        .imm_sel(imm_sel),
        .immediate(immediate)
    );

    alu alu_unit (
        .alu_a(alu_a),
        .alu_b(alu_b),
        .alu_op(alu_op),
        .alu_result(alu_result)
    );

    branch_comparator branch_comparator_unit (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .branch_op(branch_op),
        .branch_taken(branch_taken)
    );

    data_memory data_memory_unit (
        .clk(clk),
        .mem_read(mem_read && !reset),
        .mem_write(mem_write && !reset),
        .mem_width(mem_width),
        .load_ext(load_ext),
        .addr(alu_result),
        .write_data(rs2_data),
        .read_data(memory_data)
    );

    writeback_mux writeback_mux_unit (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .pc_plus4(pc_plus4),
        .wb_select(wb_select),
        .writeback_data(writeback_data)
    );

endmodule
