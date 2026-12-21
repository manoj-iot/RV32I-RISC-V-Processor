`timescale 1ns/1ps

module tb_immediate_generator;

    localparam [2:0] IMM_I = 3'b000;
    localparam [2:0] IMM_S = 3'b001;
    localparam [2:0] IMM_B = 3'b010;
    localparam [2:0] IMM_U = 3'b011;
    localparam [2:0] IMM_J = 3'b100;

    localparam [31:0] TEST_INSTRUCTION = 32'hFEDCBAEF;

    reg [31:0] instruction;
    reg [2:0] imm_sel;
    wire [31:0] immediate;

    immediate_generator uut (
        .instruction(instruction),
        .imm_sel(imm_sel),
        .immediate(immediate)
    );

    task show_immediate;
        input [2:0] test_imm_sel;
        input [31:0] expected_immediate;
        begin
            imm_sel = test_imm_sel;
            #1;
            $display("format=%b instruction=0x%08h immediate=0x%08h expected=0x%08h",
                     imm_sel, instruction, immediate, expected_immediate);
        end
    endtask

    initial begin
        instruction = TEST_INSTRUCTION;
        imm_sel = IMM_I;

        show_immediate(IMM_I, 32'hFFFFFFED);
        show_immediate(IMM_S, 32'hFFFFFFF5);
        show_immediate(IMM_B, 32'hFFFFFFF4);
        show_immediate(IMM_U, 32'hFEDCB000);
        show_immediate(IMM_J, 32'hFFFCBFEC);

        $finish;
    end

endmodule
