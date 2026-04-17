module concat_1015 (
    input wire key_xkn_in0,
    input wire key_xkn_in1,
    input wire key_xkn_in2,
    input wire key_xkn_in3,
    input wire key_xkn_in4,
    input wire key_xkn_in5,
    input wire key_xkn_in6,
    input wire key_xkn_in7,
    input wire key_xkn_in8,
    input wire key_xkn_in9,
    output wire [9:0] key_xkn_out
);

    // 将单独的输入引脚合并为10位输出信号
    assign key_xkn_out = {key_xkn_in9, key_xkn_in8, key_xkn_in7, key_xkn_in6, key_xkn_in5,
                     key_xkn_in4, key_xkn_in3, key_xkn_in2, key_xkn_in1, key_xkn_in0};

endmodule