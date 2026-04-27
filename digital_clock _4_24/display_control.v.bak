// ============================================================
// 模块名：display_control
// 功能：动态扫描驱动8个七段数码管
//       支持多种显示模式（时间/校时/闹钟/秒表）
// 时钟：1kHz扫描时钟，每位1ms，8位共8ms刷新周期
// ============================================================
module display_control (
    input  wire       clk_1khz,
    input  wire       rst_n,
    input  wire [2:0] display_mode,
    input  wire       set_time_en,
    input  wire       set_alarm_en,
    input  wire       sw_running,
    // 时间数据
    input  wire [7:0] hour,
    input  wire [7:0] min,
    input  wire [7:0] sec,
    // 闹钟数据
    input  wire [7:0] alarm_hour,
    input  wire [7:0] alarm_min,
    // 秒表数据
    input  wire [7:0] sw_min,
    input  wire [7:0] sw_sec,
    input  wire [7:0] sw_cs,
    // 闹钟响铃标志
    input  wire       alarm_on,
    // 输出
    output reg  [7:0] seg,
    output reg  [7:0] sel
);

    // ---- 显示模式定义 ----
    localparam TIME_DISP   = 3'd0;
    localparam SET_HOUR    = 3'd1;
    localparam SET_MIN     = 3'd2;
    localparam ALM_HOUR    = 3'd3;
    localparam ALM_MIN     = 3'd4;
    localparam STOPWATCH   = 3'd5;
    localparam ALM_RINGING = 3'd6;

    // ---- 扫描计数器 ----
    reg [2:0] scan_cnt;
    always @(posedge clk_1khz or negedge rst_n) begin
        if (!rst_n)
            scan_cnt <= 3'd0;
        else
            scan_cnt <= scan_cnt + 1'b1;
    end

    // ---- 闪烁计数器（用于设置模式闪烁显示）----
    reg [9:0] blink_cnt;
    wire      blink_en;
    always @(posedge clk_1khz or negedge rst_n) begin
        if (!rst_n)
            blink_cnt <= 10'd0;
        else
            blink_cnt <= blink_cnt + 1'b1;
    end
    assign blink_en = blink_cnt[9];  // 500ms闪烁周期

    // ---- 待显示数据（8个数码）----
    reg [7:0] disp_data [7:0];  // 每个数码的BCD值
    reg [7:0] disp_dp;          // 小数点标志

    // ---- 数据选择逻辑 ----
    always @(*) begin
        // 默认全灭
        disp_data[0] = 4'h0;
        disp_data[1] = 4'h0;
        disp_data[2] = 4'h0;
        disp_data[3] = 4'h0;
        disp_data[4] = 4'h0;
        disp_data[5] = 4'h0;
        disp_data[6] = 4'h0;
        disp_data[7] = 4'h0;
        disp_dp = 8'h00;

        case (display_mode)
            // ---- 模式0：正常时间显示 (HH:MM:SS) ----
            TIME_DISP: begin
                disp_data[7] = hour[7:4];      // 时十位
                disp_data[6] = hour[3:0];      // 时个位
                disp_data[5] = min[7:4];       // 分十位
                disp_data[4] = min[3:0];       // 分个位
                disp_data[3] = sec[7:4];       // 秒十位
                disp_data[2] = sec[3:0];       // 秒个位
                disp_data[1] = 4'h0;           // 空
                disp_data[0] = 4'h0;           // 空
                // 冒号显示（通过DP实现）
                disp_dp[6] = 1'b1;  // 时分之间冒号
                disp_dp[4] = 1'b1;  // 分秒之间冒号
            end

            // ---- 模式1：校时-小时设置 ----
            SET_HOUR: begin
                // 显示 HH:MM:--
                if (blink_en) begin
                    disp_data[7] = hour[7:4];
                    disp_data[6] = hour[3:0];
                end
                disp_data[5] = min[7:4];
                disp_data[4] = min[3:0];
                disp_data[3] = 4'hF;  // --
                disp_data[2] = 4'hF;  // --
                disp_dp[6] = 1'b1;
            end

            // ---- 模式2：校时-分钟设置 ----
            SET_MIN: begin
                // 显示 HH:MM:--
                disp_data[7] = hour[7:4];
                disp_data[6] = hour[3:0];
                if (blink_en) begin
                    disp_data[5] = min[7:4];
                    disp_data[4] = min[3:0];
                end
                disp_data[3] = 4'hF;
                disp_data[2] = 4'hF;
                disp_dp[6] = 1'b1;
            end

            // ---- 模式3：闹钟-小时设置 ----
            ALM_HOUR: begin
                // 显示 HH:MM:AL
                if (blink_en) begin
                    disp_data[7] = alarm_hour[7:4];
                    disp_data[6] = alarm_hour[3:0];
                end
                disp_data[5] = alarm_min[7:4];
                disp_data[4] = alarm_min[3:0];
                disp_data[3] = 4'hA;  // A
                disp_data[2] = 4'hB;  // L
                disp_dp[6] = 1'b1;
            end

            // ---- 模式4：闹钟-分钟设置 ----
            ALM_MIN: begin
                // 显示 HH:MM:AL
                disp_data[7] = alarm_hour[7:4];
                disp_data[6] = alarm_hour[3:0];
                if (blink_en) begin
                    disp_data[5] = alarm_min[7:4];
                    disp_data[4] = alarm_min[3:0];
                end
                disp_data[3] = 4'hA;
                disp_data[2] = 4'hB;
                disp_dp[6] = 1'b1;
            end

            // ---- 模式5：秒表显示 (MM:SS:CS) ----
            STOPWATCH: begin
                disp_data[7] = sw_min[7:4];    // 分十位
                disp_data[6] = sw_min[3:0];    // 分个位
                disp_data[5] = sw_sec[7:4];    // 秒十位
                disp_data[4] = sw_sec[3:0];    // 秒个位
                disp_data[3] = sw_cs[7:4];     // 百分秒十位
                disp_data[2] = sw_cs[3:0];     // 百分秒个位
                disp_dp[6] = 1'b1;
                disp_dp[4] = 1'b1;
            end

            // ---- 模式6：闹钟响铃 ----
            ALM_RINGING: begin
                if (blink_en) begin
                    disp_data[7] = 4'hA;  // A
                    disp_data[6] = 4'hB;  // L
                    disp_data[5] = 4'hA;
                    disp_data[4] = 4'hB;
                    disp_data[3] = 4'hA;
                    disp_data[2] = 4'hB;
                end
            end

            default: begin
                // 全灭
            end
        endcase
    end

    // ---- 七段码转换与位选输出 ----
    wire [7:0] seg_code;
    bcd_to_7seg u_bcd_7seg (
        .bcd(disp_data[scan_cnt]),
        .dp(disp_dp[scan_cnt]),
        .seg(seg_code)
    );

    // ---- 动态扫描输出 ----
    always @(*) begin
        case (scan_cnt)
            3'd0: sel = 8'b1111_1110;  // 第0位
            3'd1: sel = 8'b1111_1101;  // 第1位
            3'd2: sel = 8'b1111_1011;  // 第2位
            3'd3: sel = 8'b1111_0111;  // 第3位
            3'd4: sel = 8'b1110_1111;  // 第4位
            3'd5: sel = 8'b1101_1111;  // 第5位
            3'd6: sel = 8'b1011_1111;  // 第6位
            3'd7: sel = 8'b0111_1111;  // 第7位
            default: sel = 8'b1111_1111;
        endcase

        seg = seg_code;
    end

endmodule
