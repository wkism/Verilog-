module concat_1015 (
    input wire key_in0_xkn,          // 单独的输入引脚
    input wire key_in1_xkn,
    input wire key_in2_xkn,
    input wire key_in3_xkn,
    input wire key_in4_xkn,
    input wire key_in5_xkn,
    input wire key_in6_xkn,
    input wire key_in7_xkn,
    input wire key_in8_xkn,
    input wire key_in9_xkn,
    output wire [9:0] key_out_xkn    // 10位输出信号
);

    // 将单独的输入引脚合并为10位输出信号
    assign key_out_xkn = {key_in9_xkn, key_in8_xkn, key_in7_xkn, key_in6_xkn, key_in5_xkn,
                     key_in4_xkn, key_in3_xkn, key_in2_xkn, key_in1_xkn, key_in0_xkn};

endmodule
