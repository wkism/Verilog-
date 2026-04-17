module fan_4bit_1015(
    input  [3:0] in_xkn,
    output [3:0] out_xkn
);
    assign out_xkn = ~in_xkn;
endmodule