`timescale 1ns/1ps

// 64 KiB byte-addressed data memory with asynchronous reads and clocked writes.
// Four byte-lane banks preserve little-endian accesses while allowing each
// bank to infer distributed RAM with one read and one write address.
// mem_read/mem_write qualify access; mem_width/load_ext control loads.
// addr is a byte address, write_data is store data (rs2_data), and read_data
// is the combinational load result.
module data_memory (
    input clk,
    input mem_read,
    input mem_write,
    input [1:0] mem_width,
    input load_ext,
    input [31:0] addr,
    input [31:0] write_data,
    output reg [31:0] read_data
);

    localparam [1:0] WIDTH_B = 2'b00;
    localparam [1:0] WIDTH_H = 2'b01;
    localparam [1:0] WIDTH_W = 2'b10;

    localparam LOAD_UNSIGNED = 1'b1;
    localparam DATA_WORDS = 16384;

    // Lane 0 holds addresses ending in 00; lane 3 holds addresses ending in 11.
    // addr[15:2] selects one of 16K words in each lane.
    (* ram_style = "distributed" *) reg [7:0] byte_lane_0 [0:DATA_WORDS-1];
    (* ram_style = "distributed" *) reg [7:0] byte_lane_1 [0:DATA_WORDS-1];
    (* ram_style = "distributed" *) reg [7:0] byte_lane_2 [0:DATA_WORDS-1];
    (* ram_style = "distributed" *) reg [7:0] byte_lane_3 [0:DATA_WORDS-1];

    reg [7:0] lane_0_data;
    reg [7:0] lane_1_data;
    reg [7:0] lane_2_data;
    reg [7:0] lane_3_data;
    reg [7:0] byte_data;
    reg [15:0] half_data;

    // Read all four lanes at one word address, then select/extend the requested
    // byte or halfword, or combine all lanes for a word load.
    always @* begin
        lane_0_data = byte_lane_0[addr[15:2]];
        lane_1_data = byte_lane_1[addr[15:2]];
        lane_2_data = byte_lane_2[addr[15:2]];
        lane_3_data = byte_lane_3[addr[15:2]];

        byte_data = 8'b0;
        half_data = 16'b0;
        read_data = 32'b0;

        if (mem_read && (addr[31:16] == 16'h0001)) begin
            if (mem_width == WIDTH_B) begin
                if (addr[1:0] == 2'b00)
                    byte_data = lane_0_data;
                else if (addr[1:0] == 2'b01)
                    byte_data = lane_1_data;
                else if (addr[1:0] == 2'b10)
                    byte_data = lane_2_data;
                else
                    byte_data = lane_3_data;

                if (load_ext == LOAD_UNSIGNED)
                    read_data = {24'b0, byte_data};
                else
                    read_data = {{24{byte_data[7]}}, byte_data};
            end else if (mem_width == WIDTH_H) begin
                if (addr[0] == 1'b0) begin
                    if (addr[1] == 1'b0)
                        half_data = {lane_1_data, lane_0_data};
                    else
                        half_data = {lane_3_data, lane_2_data};

                    if (load_ext == LOAD_UNSIGNED)
                        read_data = {16'b0, half_data};
                    else
                        read_data = {{16{half_data[15]}}, half_data};
                end else begin
                    read_data = 32'hxxxxxxxx;
                end
            end else if (mem_width == WIDTH_W) begin
                if (addr[1:0] == 2'b00)
                    read_data = {lane_3_data, lane_2_data,
                                 lane_1_data, lane_0_data};
                else
                    read_data = 32'hxxxxxxxx;
            end else begin
                read_data = 32'hxxxxxxxx;
            end
        end
    end

    reg write_enable_0;
    reg write_enable_1;
    reg write_enable_2;
    reg write_enable_3;
    reg [7:0] write_byte_0;
    reg [7:0] write_byte_1;
    reg [7:0] write_byte_2;
    reg [7:0] write_byte_3;

    // Decode the store into per-lane enables and bytes. Aligned halfwords use
    // lanes 0/1 or 2/3; aligned words update all four lanes together.
    always @* begin
        write_enable_0 = 1'b0;
        write_enable_1 = 1'b0;
        write_enable_2 = 1'b0;
        write_enable_3 = 1'b0;
        write_byte_0 = 8'b0;
        write_byte_1 = 8'b0;
        write_byte_2 = 8'b0;
        write_byte_3 = 8'b0;

        if (mem_write && (addr[31:16] == 16'h0001)) begin
            if (mem_width == WIDTH_B) begin
                if (addr[1:0] == 2'b00) begin
                    write_enable_0 = 1'b1;
                    write_byte_0 = write_data[7:0];
                end else if (addr[1:0] == 2'b01) begin
                    write_enable_1 = 1'b1;
                    write_byte_1 = write_data[7:0];
                end else if (addr[1:0] == 2'b10) begin
                    write_enable_2 = 1'b1;
                    write_byte_2 = write_data[7:0];
                end else begin
                    write_enable_3 = 1'b1;
                    write_byte_3 = write_data[7:0];
                end
            end else if (mem_width == WIDTH_H) begin
                if (addr[0] == 1'b0) begin
                    if (addr[1] == 1'b0) begin
                        write_enable_0 = 1'b1;
                        write_enable_1 = 1'b1;
                        write_byte_0 = write_data[7:0];
                        write_byte_1 = write_data[15:8];
                    end else begin
                        write_enable_2 = 1'b1;
                        write_enable_3 = 1'b1;
                        write_byte_2 = write_data[7:0];
                        write_byte_3 = write_data[15:8];
                    end
                end
            end else if (mem_width == WIDTH_W) begin
                if (addr[1:0] == 2'b00) begin
                    write_enable_0 = 1'b1;
                    write_enable_1 = 1'b1;
                    write_enable_2 = 1'b1;
                    write_enable_3 = 1'b1;
                    write_byte_0 = write_data[7:0];
                    write_byte_1 = write_data[15:8];
                    write_byte_2 = write_data[23:16];
                    write_byte_3 = write_data[31:24];
                end
            end
        end
    end

    // One clocked write port per distributed-RAM bank.
    always @(posedge clk) begin
        if (write_enable_0)
            byte_lane_0[addr[15:2]] <= write_byte_0;
    end

    always @(posedge clk) begin
        if (write_enable_1)
            byte_lane_1[addr[15:2]] <= write_byte_1;
    end

    always @(posedge clk) begin
        if (write_enable_2)
            byte_lane_2[addr[15:2]] <= write_byte_2;
    end

    always @(posedge clk) begin
        if (write_enable_3)
            byte_lane_3[addr[15:2]] <= write_byte_3;
    end

endmodule
