module slice10_1015 (
    input wire [9:0] key_in_xkn,     // 10位输入信号
    output wire key_out0_xkn,        // 单独的输出引脚
    output wire key_out1_xkn,
    output wire key_out2_xkn,
    output wire key_out3_xkn,
    output wire key_out4_xkn,
    output wire key_out5_xkn,
    output wire key_out6_xkn,
    output wire key_out7_xkn,
    output wire key_out8_xkn,
    output wire key_out9_xkn
);

    // 将10位输入信号拆分为单独的输出引脚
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
