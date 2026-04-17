module fan_6bit_1015(
    input  [5:0] in_xkn,
    output [5:0] out_xkn
);
    assign out_xkn = ~in_xkn;
endmodule