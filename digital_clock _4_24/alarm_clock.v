// ============================================================
// 模块名：alarm_clock（修正版）
// 修改：删除 initial 块；calc_snooze 引入 h_tmp 避免同名冲突
//       闹钟设置改用 clk 块捕获按键脉冲
// ============================================================
module alarm_clock (
    input  wire       clk_1hz,
    input  wire       clk,
    input  wire       rst_n,
    input  wire       set_alarm_en,
    input  wire       set_alarm_hour_add,
    input  wire       set_alarm_min_add,
    input  wire       alarm_confirm,
    input  wire [7:0] current_hour,
    input  wire [7:0] current_min,
    input  wire [7:0] current_sec,
    input  wire       snooze,
    input  wire       stop,
    output reg  [7:0] alarm_hour,
    output reg  [7:0] alarm_min,
    output reg        alarm_on,
    output reg        alarm_trigger
);

    // ---- BCD加法函数 ----
    function [7:0] bcd_hour_inc;
        input [7:0] h_in;
        begin
            if      (h_in == 8'h23)       bcd_hour_inc = 8'h00;
            else if (h_in[3:0] == 4'h9)   bcd_hour_inc = {h_in[7:4]+4'h1, 4'h0};
            else                           bcd_hour_inc = h_in + 8'h01;
        end
    endfunction

    function [7:0] bcd_min_inc;
        input [7:0] m_in;
        begin
            if      (m_in == 8'h59)       bcd_min_inc = 8'h00;
            else if (m_in[3:0] == 4'h9)   bcd_min_inc = {m_in[7:4]+4'h1, 4'h0};
            else                           bcd_min_inc = m_in + 8'h01;
        end
    endfunction

    // ---- 贪睡目标时间 +10 分钟（修正：使用 h_tmp 避免同名冲突）----
    task calc_snooze;
        input  [7:0] h_in, m_in;
        output [7:0] h_out, m_out;
        reg    [7:0] m_tmp, h_tmp;
        integer i;
        begin
            m_tmp = m_in;
            h_tmp = h_in;    // 使用局部变量，不再同名
            for (i = 0; i < 10; i = i + 1) begin
                if (m_tmp == 8'h59) begin
                    m_tmp = 8'h00;
                    h_tmp = bcd_hour_inc(h_tmp);  // 函数调用，结果明确
                end else if (m_tmp[3:0] == 4'h9)
                    m_tmp = {m_tmp[7:4]+4'h1, 4'h0};
                else
                    m_tmp = m_tmp + 8'h01;
            end
            h_out = h_tmp;
            m_out = m_tmp;
        end
    endtask

    reg [7:0] snooze_hour, snooze_min;
    reg       snooze_active;

    // ---- 闹钟时间设置（改用 clk 捕获按键脉冲）----
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alarm_hour <= 8'h07;
            alarm_min  <= 8'h00;
        end else if (set_alarm_en) begin
            if (set_alarm_hour_add)
                alarm_hour <= bcd_hour_inc(alarm_hour);
            if (set_alarm_min_add)
                alarm_min  <= bcd_min_inc(alarm_min);
        end
    end

    // ---- 闹钟触发与状态控制（1Hz）----
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n) begin
            alarm_on      <= 1'b0;
            alarm_trigger <= 1'b0;
            snooze_active <= 1'b0;
            snooze_hour   <= 8'h00;
            snooze_min    <= 8'h00;
        end else begin
            alarm_trigger <= 1'b0;
            if (stop) begin
                alarm_on      <= 1'b0;
                snooze_active <= 1'b0;
            end else if (snooze && alarm_on) begin
                alarm_on      <= 1'b0;
                snooze_active <= 1'b1;
                // 修正：使用函数，传入独立变量
                calc_snooze(current_hour, current_min,
                            snooze_hour, snooze_min);
            end else if (current_sec == 8'h00) begin
                if (snooze_active) begin
                    if (current_hour == snooze_hour &&
                        current_min  == snooze_min) begin
                        alarm_on      <= 1'b1;
                        alarm_trigger <= 1'b1;
                        snooze_active <= 1'b0;
                    end
                end else begin
                    if (current_hour == alarm_hour &&
                        current_min  == alarm_min) begin
                        alarm_on      <= 1'b1;
                        alarm_trigger <= 1'b1;
                    end
                end
            end
        end
    end

endmodule

