// ============================================================
// 模块名：alarm_clock
// 功能：设置闹钟时间，时间匹配时触发，支持贪睡10分钟
// ============================================================
module alarm_clock (
    input  wire       clk_1hz,
    input  wire       clk,
    input  wire       rst_n,
    // 设置控制
    input  wire       set_alarm_en,
    input  wire       set_alarm_hour_add,
    input  wire       set_alarm_min_add,
    input  wire       alarm_confirm,
    // 当前时间
    input  wire [7:0] current_hour,
    input  wire [7:0] current_min,
    input  wire [7:0] current_sec,
    // 闹钟操作
    input  wire       snooze,         // 贪睡
    input  wire       stop,           // 停止
    // 闹钟输出
    output reg  [7:0] alarm_hour,
    output reg  [7:0] alarm_min,
    output reg        alarm_on,       // 正在响铃
    output reg        alarm_trigger   // 触发脉冲
);

    // ---- BCD加法任务（复用time_counter中相同逻辑）----
    task bcd_hour_inc;
        output [7:0] h;
        input  [7:0] h_in;
        begin
            if (h_in == 8'h23)       h = 8'h00;
            else if (h_in[3:0]==4'h9) h = {h_in[7:4]+4'h1, 4'h0};
            else                      h = h_in + 8'h01;
        end
    endtask

    task bcd_min_inc;
        output [7:0] m;
        input  [7:0] m_in;
        begin
            if (m_in == 8'h59)       m = 8'h00;
            else if (m_in[3:0]==4'h9) m = {m_in[7:4]+4'h1, 4'h0};
            else                      m = m_in + 8'h01;
        end
    endtask

    // ---- 贪睡时间计算（+10分钟）----
    reg [7:0] snooze_hour, snooze_min;
    reg       snooze_active;

    // 贪睡目标时间 = 当前触发时间 + 10分钟
    task calc_snooze;
        input  [7:0] h_in, m_in;
        output [7:0] h_out, m_out;
        reg    [7:0] m_tmp;
        integer i;
        begin
            m_tmp = m_in;
            h_out = h_in;
            // 分钟+10，BCD加法循环10次
            for (i = 0; i < 10; i = i+1) begin
                if (m_tmp == 8'h59) begin
                    m_tmp = 8'h00;
                    bcd_hour_inc(h_out, h_out);
                end
                else if (m_tmp[3:0] == 4'h9)
                    m_tmp = {m_tmp[7:4]+4'h1, 4'h0};
                else
                    m_tmp = m_tmp + 8'h01;
            end
            m_out = m_tmp;
        end
    endtask

    // ---- 初始化闹钟时间 ----
    initial begin
        alarm_hour = 8'h07;  // 默认闹钟07:00
        alarm_min  = 8'h00;
    end

    // ---- 闹钟时间设置 ----
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alarm_hour <= 8'h07;
            alarm_min  <= 8'h00;
        end
        else if (set_alarm_en) begin
            if (set_alarm_hour_add)
                bcd_hour_inc(alarm_hour, alarm_hour);
            if (set_alarm_min_add)
                bcd_min_inc(alarm_min, alarm_min);
        end
    end

    // ---- 闹钟触发与状态控制 ----
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n) begin
            alarm_on      <= 1'b0;
            alarm_trigger <= 1'b0;
            snooze_active <= 1'b0;
            snooze_hour   <= 8'h00;
            snooze_min    <= 8'h00;
        end
        else begin
            alarm_trigger <= 1'b0;  // 默认清除

            // 停止闹钟
            if (stop) begin
                alarm_on      <= 1'b0;
                snooze_active <= 1'b0;
            end

            // 贪睡：延迟10分钟
            else if (snooze && alarm_on) begin
                alarm_on      <= 1'b0;
                snooze_active <= 1'b1;
                calc_snooze(current_hour, current_min,
                            snooze_hour, snooze_min);
            end

            // 正常时间匹配检测（每分钟开始时触发，秒=00）
            else if (current_sec == 8'h00) begin
                if (snooze_active) begin
                    // 检查贪睡时间
                    if (current_hour == snooze_hour &&
                        current_min  == snooze_min) begin
                        alarm_on      <= 1'b1;
                        alarm_trigger <= 1'b1;
                        snooze_active <= 1'b0;
                    end
                end
                else begin
                    // 检查正常闹钟时间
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
