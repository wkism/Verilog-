// ============================================================
// 模块名：main_control
// 功能：系统核心状态机，控制模式切换与各模块使能
// 状态定义：
//   TIME_DISP     正常显示时间
//   SET_HOUR      校时-设置小时
//   SET_MIN       校时-设置分钟
//   ALM_HOUR      闹钟-设置小时
//   ALM_MIN       闹钟-设置分钟
//   STOPWATCH     秒表模式
//   ALM_RINGING   闹钟响铃
// ============================================================
module main_control (
    input  wire       clk,
    input  wire       rst_n,
    // 按键输入
    input  wire       key_mode,
    input  wire       key_add,
    input  wire       key_confirm,
    input  wire       key_add_long,
    // 闹钟触发
    input  wire       alarm_trigger,
    // 秒表运行标志
    input  wire       sw_running,

    // 显示模式
    output reg  [2:0] display_mode,

    // 时间校准
    output reg        set_time_en,
    output wire       set_hour_add,
    output wire       set_min_add,
    output wire       time_confirm,

    // 闹钟控制
    output reg        set_alarm_en,
    output wire       set_alarm_hour_add,
    output wire       set_alarm_min_add,
    output wire       alarm_confirm,
    output reg        alarm_snooze,
    output reg        alarm_stop,

    // 秒表控制
    output reg        sw_start,
    output reg        sw_stop,
    output reg        sw_reset
);

    // ---- 状态编码 ----
    localparam TIME_DISP   = 3'd0;
    localparam SET_HOUR    = 3'd1;
    localparam SET_MIN     = 3'd2;
    localparam ALM_HOUR    = 3'd3;
    localparam ALM_MIN     = 3'd4;
    localparam STOPWATCH   = 3'd5;
    localparam ALM_RINGING = 3'd6;

    reg [2:0] state, next_state;

    // ---- 状态寄存器 ----
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= TIME_DISP;
        else
            state <= next_state;
    end

    // ---- 次态逻辑 ----
    always @(*) begin
        next_state = state;
        case (state)
            TIME_DISP: begin
                if (alarm_trigger)
                    next_state = ALM_RINGING;
                else if (key_mode)
                    next_state = SET_HOUR;      // MODE→校时
            end

            SET_HOUR: begin
                if (key_mode)
                    next_state = SET_MIN;        // MODE→设置分
                else if (key_confirm)
                    next_state = TIME_DISP;      // CONFIRM→退出
            end

            SET_MIN: begin
                if (key_mode)
                    next_state = ALM_HOUR;       // MODE→闹钟小时
                else if (key_confirm)
                    next_state = TIME_DISP;      // CONFIRM→退出
            end

            ALM_HOUR: begin
                if (key_mode)
                    next_state = ALM_MIN;        // MODE→闹钟分钟
                else if (key_confirm)
                    next_state = TIME_DISP;
            end

            ALM_MIN: begin
                if (key_mode)
                    next_state = STOPWATCH;      // MODE→秒表
                else if (key_confirm)
                    next_state = TIME_DISP;
            end

            STOPWATCH: begin
                if (key_mode)
                    next_state = TIME_DISP;      // MODE→回到时间显示
            end

            ALM_RINGING: begin
                if (key_add)
                    next_state = TIME_DISP;      // ADD→贪睡（10分钟后再响）
                else if (key_confirm)
                    next_state = TIME_DISP;      // CONFIRM→关闭闹钟
            end

            default: next_state = TIME_DISP;
        endcase
    end

    // ---- 输出逻辑 ----
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            display_mode   <= 3'd0;
            set_time_en    <= 1'b0;
            set_alarm_en   <= 1'b0;
            alarm_snooze   <= 1'b0;
            alarm_stop     <= 1'b0;
            sw_start       <= 1'b0;
            sw_stop        <= 1'b0;
            sw_reset       <= 1'b0;
        end
        else begin
            // 默认清除脉冲信号
            alarm_snooze <= 1'b0;
            alarm_stop   <= 1'b0;
            sw_start     <= 1'b0;
            sw_stop      <= 1'b0;
            sw_reset     <= 1'b0;

            case (state)
                TIME_DISP: begin
                    display_mode <= 3'd0;
                    set_time_en  <= 1'b0;
                    set_alarm_en <= 1'b0;
                end

                SET_HOUR: begin
                    display_mode <= 3'd1;
                    set_time_en  <= 1'b1;
                    set_alarm_en <= 1'b0;
                end

                SET_MIN: begin
                    display_mode <= 3'd2;
                    set_time_en  <= 1'b1;
                    set_alarm_en <= 1'b0;
                end

                ALM_HOUR: begin
                    display_mode <= 3'd3;
                    set_time_en  <= 1'b0;
                    set_alarm_en <= 1'b1;
                end

                ALM_MIN: begin
                    display_mode <= 3'd4;
                    set_time_en  <= 1'b0;
                    set_alarm_en <= 1'b1;
                end

                STOPWATCH: begin
                    display_mode <= 3'd5;
                    set_time_en  <= 1'b0;
                    set_alarm_en <= 1'b0;
                    // ADD键控制秒表
                    if (key_add) begin
                        if (sw_running)
                            sw_stop  <= 1'b1;
                        else
                            sw_start <= 1'b1;
                    end
                    // CONFIRM键复位秒表
                    if (key_confirm && !sw_running)
                        sw_reset <= 1'b1;
                end

                ALM_RINGING: begin
                    display_mode <= 3'd6;
                    if (key_add)
                        alarm_snooze <= 1'b1;  // 贪睡
                    if (key_confirm)
                        alarm_stop   <= 1'b1;  // 停止
                end
            endcase
        end
    end

    // ---- 控制信号路由 ----
    // 时间设置：只有在SET_HOUR/SET_MIN时有效
    assign set_hour_add = set_time_en &
                          (state == SET_HOUR) &
                          (key_add | key_add_long);

    assign set_min_add  = set_time_en &
                          (state == SET_MIN) &
                          (key_add | key_add_long);

    assign time_confirm = set_time_en & key_confirm;

    // 闹钟设置：只有在ALM_HOUR/ALM_MIN时有效
    assign set_alarm_hour_add = set_alarm_en &
                                (state == ALM_HOUR) &
                                (key_add | key_add_long);

    assign set_alarm_min_add  = set_alarm_en &
                                (state == ALM_MIN) &
                                (key_add | key_add_long);

    assign alarm_confirm = set_alarm_en & key_confirm;

endmodule
