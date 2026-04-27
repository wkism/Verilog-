// ============================================================
// 模块名：digital_clock
// 功能：数字电子表顶层模块，集成所有子模块
// 输入：clk(50MHz), rst_n, key[2:0]
// 输出：seg[7:0], sel[7:0], buzzer_clock
// ============================================================
module digital_clock (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [2:0] key,
    output wire [7:0] seg,
    output wire [7:0] sel,
    output wire       buzzer_clock
);

    // ---- 时钟分频信号 ----
    wire clk_1hz, clk_100hz, clk_1khz, clk_10khz;

    // ---- 按键信号 ----
    wire key_mode, key_add, key_confirm, key_add_long, key_mode_long;

    // ---- 时间数据 ----
    wire [7:0] hour, min, sec;

    // ---- 闹钟数据 ----
    wire [7:0] alarm_hour, alarm_min;
    wire       alarm_trigger, alarm_on;

    // ---- 秒表数据 ----
    wire [7:0] sw_min, sw_sec, sw_cs;
    wire       sw_running;

    // ---- 控制信号 ----
    wire [2:0] display_mode;
    wire       set_time_en, set_hour_add, set_min_add, time_confirm;
    wire       set_alarm_en, set_alarm_hour_add, set_alarm_min_add, alarm_confirm;
    wire       alarm_snooze, alarm_stop;
    wire       sw_start, sw_stop, sw_reset;

    // ============================================================
    // 子模块例化
    // ============================================================

    // 1. 时钟分频
    clk_divider_clock u_clk_divider (
        .clk_50m(clk),
        .rst_n(rst_n),
        .clk_1hz(clk_1hz),
        .clk_100hz(clk_100hz),
        .clk_1khz(clk_1khz),
        .clk_10khz(clk_10khz)
    );

    // 2. 按键控制
    key_control u_key_control (
        .clk_100hz(clk_100hz),
        .rst_n(rst_n),
        .key_in(key),
        .key_mode(key_mode),
        .key_add(key_add),
        .key_confirm(key_confirm),
        .key_add_long(key_add_long),
        .key_mode_long(key_mode_long)
    );

    // 3. 主控状态机
    main_control u_main_control (
        .clk(clk),
        .rst_n(rst_n),
        .key_mode(key_mode),
        .key_add(key_add),
        .key_confirm(key_confirm),
        .key_add_long(key_add_long),
        .alarm_trigger(alarm_trigger),
        .sw_running(sw_running),
        .display_mode(display_mode),
        .set_time_en(set_time_en),
        .set_hour_add(set_hour_add),
        .set_min_add(set_min_add),
        .time_confirm(time_confirm),
        .set_alarm_en(set_alarm_en),
        .set_alarm_hour_add(set_alarm_hour_add),
        .set_alarm_min_add(set_alarm_min_add),
        .alarm_confirm(alarm_confirm),
        .alarm_snooze(alarm_snooze),
        .alarm_stop(alarm_stop),
        .sw_start(sw_start),
        .sw_stop(sw_stop),
        .sw_reset(sw_reset)
    );

    // 4. 时间计数器
    time_counter u_time_counter (
        .clk_1hz(clk_1hz),
        .clk(clk),
        .rst_n(rst_n),
        .set_time_en(set_time_en),
        .set_hour_add(set_hour_add),
        .set_min_add(set_min_add),
        .confirm(time_confirm),
        .hour(hour),
        .min(min),
        .sec(sec)
    );

    // 5. 闹钟模块
    alarm_clock u_alarm_clock (
        .clk_1hz(clk_1hz),
        .clk(clk),
        .rst_n(rst_n),
        .set_alarm_en(set_alarm_en),
        .set_alarm_hour_add(set_alarm_hour_add),
        .set_alarm_min_add(set_alarm_min_add),
        .alarm_confirm(alarm_confirm),
        .current_hour(hour),
        .current_min(min),
        .current_sec(sec),
        .snooze(alarm_snooze),
        .stop(alarm_stop),
        .alarm_hour(alarm_hour),
        .alarm_min(alarm_min),
        .alarm_on(alarm_on),
        .alarm_trigger(alarm_trigger)
    );

    // 6. 秒表模块
    stopwatch u_stopwatch (
        .clk_10khz(clk_10khz),
        .rst_n(rst_n),
        .sw_start(sw_start),
        .sw_stop(sw_stop),
        .sw_reset(sw_reset),
        .sw_min(sw_min),
        .sw_sec(sw_sec),
        .sw_cs(sw_cs),
        .sw_running(sw_running)
    );

    // 7. 显示控制
    display_control u_display_control (
        .clk_1khz(clk_1khz),
        .rst_n(rst_n),
        .display_mode(display_mode),
        .set_time_en(set_time_en),
        .set_alarm_en(set_alarm_en),
        .sw_running(sw_running),
        .hour(hour),
        .min(min),
        .sec(sec),
        .alarm_hour(alarm_hour),
        .alarm_min(alarm_min),
        .sw_min(sw_min),
        .sw_sec(sw_sec),
        .sw_cs(sw_cs),
        .alarm_on(alarm_on),
        .seg(seg),
        .sel(sel)
    );

    // 8. 蜂鸣器控制
    buzzer_control u_buzzer_control (
        .clk(clk),
        .rst_n(rst_n),
        .alarm_on(alarm_on),
        .buzzer(buzzer_clock)
    );

endmodule
