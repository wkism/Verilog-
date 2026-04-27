module sound_generator (
    input        clk,
    input        rst_n,
    input  [4:0] note_addr,
    input        note_valid,
    output       audio_out
    // 说明：audio_en已移除，frequency_counter在!en时
    // 自动将f_out置0，顶层无需额外使能门控
);
 
    wire [16:0] div_factor;
 
    // ROM读取分频因子（对应文档图1）
    freq_rom u_freq_rom (
        .addr (note_addr),
        .flag (note_valid),
        .data (div_factor)
    );
 
    // 频率计数器（对应文档图2）
    frequency_counter u_freq_counter (
        .clk        (clk),
        .rst_n      (rst_n),
        .div_factor (div_factor),
        .en         (note_valid),
        .f_out      (audio_out)
    );
 
endmodule
