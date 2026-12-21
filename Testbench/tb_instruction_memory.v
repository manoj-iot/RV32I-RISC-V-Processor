`timescale 1ns/1ps

module tb_instruction_memory;

    localparam IMAGE_FILE =
        "Program/risc_v_test.hex";

    reg [31:0] addr;
    wire [31:0] instr;
    integer errors;

    instruction_memory #(
        .INIT_FILE(IMAGE_FILE)
    ) uut (
        .addr(addr),
        .instr(instr)
    );

    task check_instruction;
        input [31:0] test_addr;
        input [31:0] expected_instr;
        begin
            addr = test_addr;
            #1;
            if (instr !== expected_instr) begin
                $display("FAIL: address 0x%08h expected 0x%08h, got 0x%08h",
                         test_addr, expected_instr, instr);
                errors = errors + 1;
            end else begin
                $display("PASS: address 0x%08h -> instruction 0x%08h",
                         test_addr, instr);
            end
        end
    endtask//for 

    initial begin
        /*$dumpfile("tb_instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);*/ //no need here as iam gonna use a vivado tool for sim

        errors = 0;
        addr = 32'h00000000;

        check_instruction(32'h00000000, 32'h00A00093);
        check_instruction(32'h00000004, 32'h00500113);
        check_instruction(32'h00000008, 32'h002081B3);
        check_instruction(32'h0000000C, 32'h40208233);
        check_instruction(32'h00000010, 32'hFFB08293);
        check_instruction(32'h00000014, 32'h0000006F);
        check_instruction(32'h00010000, 32'h00000000);
        check_instruction(32'h00000001, 32'h00000000);
/*here the expected result is the machine code of the isntructions that are present
in the .hex file we have already given 
IMPORTANT NOTE: changing the spource file of  the machine code need to be changed the expected instr
in the tb so that the the comparison may hapen correctly

*/
        if (errors == 0)
            $display("All instruction memory tests passed.");
        else
            $display("Instruction memory test failed with %0d error(s).",
                     errors);

        $finish;
    end

endmodule
