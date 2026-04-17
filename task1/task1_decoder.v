module task1_decoder (
    input        clk,       // 系统时钟（可选，此任务不需要）
    input        rst_n,     // 复位信号（可选）
    input  [2:0] sw,        // 三个开关按键
    output [7:0] led        // 八个LED灯
);

    // 直接连接
    decoder_3to8 u_decoder (
        .sw(sw),
        .en(~rst_n),           // 始终使能
        .led(led)
    );

endmodule
