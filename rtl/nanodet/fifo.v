`timescale 1ns / 1ps

// FIFO dong bo (show-ahead)
module fifo #(
    parameter DW = 32,
    parameter AW = 4
)(
    input  wire          clk,
    input  wire          rstn,
    input  wire          wr_en,
    input  wire [DW-1:0] wr_data,
    output wire          full,
    input  wire          rd_en,
    output wire [DW-1:0] rd_data,
    output wire          empty,
    output reg  [AW:0]   count
);
    reg [DW-1:0] mem [0:(1<<AW)-1];
    reg [AW-1:0] wp, rp;
    assign full    = (count == (1 << AW));
    assign empty   = (count == 0);
    assign rd_data = mem[rp];
    wire do_wr = wr_en & ~full;
    wire do_rd = rd_en & ~empty;
    always @(posedge clk) begin
        if (do_wr) mem[wp] <= wr_data;
    end
    always @(posedge clk) begin
        if (!rstn) begin
            wp <= 0; rp <= 0; count <= 0;
        end else begin
            if (do_wr) wp <= wp + 1'b1;
            if (do_rd) rp <= rp + 1'b1;
            case ({do_wr, do_rd})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: ;
            endcase
        end
    end
endmodule
