module fan_3bit_1015(
    input  [2:0] in_xkn,
    output [2:0] out_xkn
);
    assign out_xkn = ~in_xkn;
endmodule