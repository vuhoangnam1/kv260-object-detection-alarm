`timescale 1ns / 1ps

// luong tu lai: dich phai co lam tron, ReLU / LeakyReLU, bao hoa INT8
module requantization (
    input  wire signed [35:0] v,
    input  wire        [4:0]  sh,
    input  wire               relu,
    input  wire               leaky,     // LeakyReLU (do doc 13/128) khi relu = 1
    output wire        [7:0]  y
);
    // rnd(t, k) = (t >>> k) + bit[k-1] cua t
    wire               neg  = v[35];
    wire               lk   = relu & leaky & neg;
    wire               zero = relu & ~leaky & neg;
    wire signed [39:0] v40  = {{4{v[35]}}, v};
    wire signed [39:0] v13  = (v40 <<< 3) + (v40 <<< 2) + v40;
    wire signed [39:0] t    = lk ? v13 : v40;
    wire        [5:0]  k    = {1'b0, sh} + (lk ? 6'd7 : 6'd0);
    wire signed [39:0] s    = t >>> k;
    wire               rb   = (k == 6'd0) ? 1'b0 : t[k - 6'd1];
    wire signed [40:0] r    = {s[39], s} + {40'd0, rb};
    assign y = zero              ? 8'h00 :
               (r > 41'sd127)    ? 8'h7F :
               (r < -41'sd128)   ? 8'h80 : r[7:0];
endmodule
