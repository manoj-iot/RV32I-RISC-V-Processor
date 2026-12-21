`timescale 1ns/1ps

module tb_riscv;

    localparam IMEM_FILE =
        "Program/risc_v_test.hex";

    reg clk;
    reg reset;
    wire [31:0] debug_pc;
    wire [31:0] debug_instruction;
    wire [31:0] register_contents [0:31];
    genvar register_number;

    riscv_top #(
        .IMEM_FILE(IMEM_FILE)
    ) uut (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .debug_instruction(debug_instruction)
    );

    // Expose architectural register values in the testbench waveform.
    generate
        for (register_number = 0; register_number < 32;
             register_number = register_number + 1) begin: register_views
            if (register_number == 0) begin: zero_register
                assign register_contents[register_number] = 32'b0;
            end else begin: other_registers
                assign register_contents[register_number] =
                    uut.register_file_unit.registers[register_number];
            end
        end
    endgenerate

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b1;

        @(posedge clk);
        #1;
        reset = 1'b0;

        $display("Executing instructions:");

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("x1=%0d (0x%08h), next PC=%08h",
                 register_contents[1], register_contents[1], debug_pc);

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("x2=%0d (0x%08h), next PC=%08h",
                 register_contents[2], register_contents[2], debug_pc);

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("x3=%0d (0x%08h), next PC=%08h",
                 register_contents[3], register_contents[3], debug_pc);

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("x4=%0d (0x%08h), next PC=%08h",
                 register_contents[4], register_contents[4], debug_pc);

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("x5=%0d (0x%08h), next PC=%08h",
                 register_contents[5], register_contents[5], debug_pc);

        $display("PC=%08h instruction=%08h", debug_pc, debug_instruction);
        @(posedge clk);
        #1;
        $display("JAL next PC=%08h", debug_pc);

        $finish;
    end

endmodule
