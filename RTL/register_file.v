`timescale 1ns/1ps

// 32 x 32-bit integer register file with two asynchronous reads and one
// rising-edge write. x0 is hardwired to zero; other registers are uninitialized.
// rs1_addr/rs2_addr select read ports; rd_addr/rd_data/reg_write control writes.
// rs1_data and rs2_data are the corresponding combinational read values.
module register_file (
    input wire clk,
    input wire reg_write,
    input wire [4:0] rs1_addr,
    input wire [4:0] rs2_addr,
    input wire [4:0] rd_addr,
    input wire [31:0] rd_data,
    output wire [31:0] rs1_data,
    output wire [31:0] rs2_data
);

    reg [31:0] registers [0:31];

    // Both read ports return zero for x0, regardless of its storage contents.
    assign rs1_data = (rs1_addr == 5'd0) ? 32'b0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'd0) ? 32'b0 : registers[rs2_addr];

    always @(posedge clk) begin
        // RV32I reserves x0 as a constant-zero register.
        if (reg_write && (rd_addr != 5'd0))
            registers[rd_addr] <= rd_data;
    end

endmodule
