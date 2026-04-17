module slice10 (
    input wire [9:0] key_in,     // 10位输入信号
    output wire key_out0,        // 单独的输出引脚
    output wire key_out1,
    output wire key_out2,
    output wire key_out3,
    output wire key_out4,
    output wire key_out5,
    output wire key_out6,
    output wire key_out7,
    output wire key_out8,
    output wire key_out9
);

    // 将10位输入信号拆分为单独的输出引脚
    assign key_out0 = key_in[0];
    assign key_out1 = key_in[1];
    assign key_out2 = key_in[2];
    assign key_out3 = key_in[3];
    assign key_out4 = key_in[4];
    assign key_out5 = key_in[5];
    assign key_out6 = key_in[6];
    assign key_out7 = key_in[7];
    assign key_out8 = key_in[8];
    assign key_out9 = key_in[9];

endmodule
