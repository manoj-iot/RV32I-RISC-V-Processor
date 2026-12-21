`timescale 1ns/1ps

// Asynchronous 64 KiB instruction ROM. INIT_FILE is a $readmemh-compatible
// file containing 32-bit instruction words, one word per line.
// Input addr is a byte address; instr is zero outside the mapped/aligned range.
module instruction_memory #(
    parameter INIT_FILE = "Program/risc_v_test.hex"
)
(
    input wire [31:0] addr,
    output wire [31:0] instr
);

    localparam WORD_COUNT = 16384;

    reg [31:0] instruction_rom [0:WORD_COUNT-1];

    initial begin
        $readmemh(INIT_FILE, instruction_rom);
    end

    // The byte address is aligned and in range; bits [15:2] select a word.
    assign instr = ((addr[31:16] == 16'h0000) && (addr[1:0] == 2'b00))
                 ? instruction_rom[addr[15:2]]
                 : 32'h00000000;

endmodule
