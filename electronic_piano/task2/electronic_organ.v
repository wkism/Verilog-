// ============================================================
// electronic_organ.v  —  顶层（修正行列方向）
//
// 引脚号完全不变，只改了col/row的Input/Output方向：
//   col[3:0]  INPUT  ← B10,D10,F9,A13   (I_SWC，列线，FPGA读取)
//   row[3:0]  OUTPUT → A14,A15,A16,C4   (O_SWR，行线，FPGA扫描)
//   clk       INPUT     PIN_T1
//   rst_n     INPUT     PIN_N18
//   buzzer    OUTPUT    PIN_B6
// ============================================================
module electronic_organ (
    input        clk,       // PIN_T1   50MHz系统时钟
    input        rst_n,     // PIN_N18  复位（低有效，正常工作时拨高）
    input  [3:0] col,       // B10,D10,F9,A13  列线INPUT ← I_SWC
    output [3:0] row,       // A14,A15,A16,C4  行线OUTPUT→ O_SWR
    output       buzzer     // PIN_B6   蜂鸣器/功放
);

    wire [4:0] key_code;
    wire       key_valid;
    wire [4:0] note_addr;
    wire       note_valid;
    wire       audio_out;

    // 键盘扫描（修正版）
    keyboard_scan u_keyboard_scan (
        .clk_50m  (clk),
        .rst_n    (rst_n),
        .col      (col),        // INPUT，列线
        .row      (row),        // OUTPUT，行线
        .key_code (key_code),
        .key_valid(key_valid)
    );

    // 按键编码：键号 → ROM地址（原文件不变）
    key_encoder u_key_encoder (
        .key_code  (key_code),
        .key_valid (key_valid),
        .note_addr (note_addr),
        .note_valid(note_valid)
    );

    // 发声器：ROM + 分频计数器（原文件不变）
    sound_generator u_sound_generator (
        .clk       (clk),
        .rst_n     (rst_n),
        .note_addr (note_addr),
        .note_valid(note_valid),
        .audio_out (audio_out)
    );

    assign buzzer = audio_out;

endmodule