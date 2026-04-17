module chaifen_1015 (
    input [9:0] key_in_xkn,      // 10位输入
    output key_out0_xkn,         // 输出位0
    output key_out1_xkn,         // 输出位1
    output key_out2_xkn,         // 输出位2
    output key_out3_xkn,         // 输出位3
    output key_out4_xkn,         // 输出位4
    output key_out5_xkn,         // 输出位5
    output key_out6_xkn,         // 输出位6
    output key_out7_xkn,         // 输出位7
    output key_out8_xkn,         // 输出位8
    output key_out9_xkn          // 输出位9
);

// 位选择分配
assign key_out0_xkn = key_in_xkn[0];
assign key_out1_xkn = key_in_xkn[1];
assign key_out2_xkn = key_in_xkn[2];
assign key_out3_xkn = key_in_xkn[3];
assign key_out4_xkn = key_in_xkn[4];
assign key_out5_xkn = key_in_xkn[5];
assign key_out6_xkn = key_in_xkn[6];
assign key_out7_xkn = key_in_xkn[7];
assign key_out8_xkn = key_in_xkn[8];
assign key_out9_xkn = key_in_xkn[9];

endmodule