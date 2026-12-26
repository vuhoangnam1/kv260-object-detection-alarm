`timescale 1ns / 1ps

// RAM 2 cong (Block RAM), doc tre 1 chu ky
module ram_sdp #(
    parameter DW = 128,
    parameter AW = 10
)(
    input  wire          clk,
    input  wire          we,
    input  wire [AW-1:0] waddr,
    input  wire [DW-1:0] wdata,
    input  wire          re,
    input  wire [AW-1:0] raddr,
    output reg  [DW-1:0] rdata
);
    (* ram_style = "block" *) reg [DW-1:0] mem [0:(1<<AW)-1];
    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
    end
    always @(posedge clk) begin
        if (re) rdata <= mem[raddr];
    end
endmodule
