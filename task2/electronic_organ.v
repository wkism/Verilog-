module electronic_organ (
    input        clk,
    input        rst_n,
    input  [3:0] row,
    output [3:0] col,
    output       buzzer
);

    wire clk_5khz, clk_1khz;
    wire [4:0] key_code;
    wire       key_valid;
    wire [4:0] note_addr;
    wire       note_valid;
    wire       audio_out, audio_en;

    // 时钟分频
    clk_divider u_clk_divider (
        .clk_50m(clk),
        .rst_n(rst_n),
        .clk_5khz(clk_5khz),
        .clk_1khz(clk_1khz)
    );

    // 键盘扫描与去抖
    keyboard_scan u_keyboard_scan (
        .clk_50m(clk),
        .clk_5khz(clk_5khz),
        .clk_1khz(clk_1khz),
        .rst_n(rst_n),
        .row(row),
        .col(col),
        .key_code(key_code),
        .key_valid(key_valid)
    );

    // 按键编码
    key_encoder u_key_encoder (
        .key_code(key_code),
        .key_valid(key_valid),
        .note_addr(note_addr),
        .note_valid(note_valid)
    );

    // 发声器
    sound_generator u_sound_generator (
        .clk(clk),
        .rst_n(rst_n),
        .note_addr(note_addr),
        .note_valid(note_valid),
        .audio_out(audio_out),
        .audio_en(audio_en)
    );

    // 输出蜂鸣器（可选：添加PWM音量控制）
    assign buzzer = audio_en ? audio_out : 1'b0;

endmodule
