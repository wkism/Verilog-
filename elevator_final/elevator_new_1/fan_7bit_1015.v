module fan_7bit_1015(
    input  [6:0] in_xkn,
    output [6:0] out_xkn
);
    assign out_xkn = ~in_xkn;
endmodule