module concat (
    input wire key_in0,          // 单独的输入引脚
    input wire key_in1,
    input wire key_in2,
    input wire key_in3,
    input wire key_in4,
    input wire key_in5,
    input wire key_in6,
    input wire key_in7,
    input wire key_in8,
    input wire key_in9,
    output wire [9:0] key_out    // 10位输出信号
);

    // 将单独的输入引脚合并为10位输出信号
    assign key_out = {key_in9, key_in8, key_in7, key_in6, key_in5,
                     key_in4, key_in3, key_in2, key_in1, key_in0};

endmodule
