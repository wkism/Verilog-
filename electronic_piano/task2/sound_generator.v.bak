module sound_generator (
    input        clk,
    input        rst_n,
    input  [4:0] note_addr,
    input        note_valid,
    output       audio_out,
    output       audio_en
);

    wire [16:0] div_factor;
    wire        rom_flag;

    // ROM读取分频因子
    freq_rom u_freq_rom (
        .addr(note_addr),
        .flag(1'b1),
        .data(div_factor)
    );

    // 频率计数器
    frequency_counter u_freq_counter (
        .clk(clk),
        .rst_n(rst_n),
        .div_factor(div_factor),
        .en(note_valid),
        .f_out(audio_out)
    );

    assign audio_en = note_valid;

endmodule
