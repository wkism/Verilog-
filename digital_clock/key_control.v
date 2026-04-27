// ============================================================
// 模块名：key_control
// 功能：三个按键的去抖、边沿检测、长按检测
// 按键定义：
//   key_in[0] = MODE键（模式切换）
//   key_in[1] = ADD键（数值增加）
//   key_in[2] = CONFIRM键（确认）
// 说明：按键低电平有效（按下为0）
// ============================================================
module key_control (
    input  wire       clk_100hz,
    input  wire       rst_n,
    input  wire [2:0] key_in,
    output wire       key_mode,       // 模式键短按脉冲
    output wire       key_add,        // 加键短按脉冲
    output wire       key_confirm,    // 确认键短按脉冲
    output wire       key_add_long,   // 加键长按（快速重复）
    output wire       key_mode_long   // 模式键长按
);

    // ---- 两级同步，消除亚稳态 ----
    reg [2:0] sync1, sync2, prev;

    always @(posedge clk_100hz or negedge rst_n) begin
        if (!rst_n) begin
            sync1 <= 3'b111;
            sync2 <= 3'b111;
            prev  <= 3'b111;
        end
        else begin
            sync1 <= key_in;
            sync2 <= sync1;
            prev  <= sync2;
        end
    end

    // ---- 短按脉冲：下降沿检测（高→低的跳变）----
    assign key_mode    = prev[0] & ~sync2[0];
    assign key_add     = prev[1] & ~sync2[1];
    assign key_confirm = prev[2] & ~sync2[2];

    // ---- 长按：ADD键持续按下超过1秒(100个100Hz周期)后，
    //           每200ms产生一个快速脉冲 ----
    reg [9:0]  long_cnt;       // 长按计数（100Hz，最大1024）
    reg [4:0]  repeat_cnt;     // 快速重复计数（200ms = 20个100Hz）
    reg        long_flag;

    always @(posedge clk_100hz or negedge rst_n) begin
        if (!rst_n) begin
            long_cnt    <= 10'd0;
            repeat_cnt  <= 5'd0;
            long_flag   <= 1'b0;
        end
        else begin
            if (!sync2[1]) begin          // ADD键被按住
                if (long_cnt < 10'd100)
                    long_cnt <= long_cnt + 1'b1;
                else begin
                    long_flag <= 1'b1;
                    if (repeat_cnt == 5'd19)  // 200ms重复
                        repeat_cnt <= 5'd0;
                    else
                        repeat_cnt <= repeat_cnt + 1'b1;
                end
            end
            else begin
                long_cnt   <= 10'd0;
                repeat_cnt <= 5'd0;
                long_flag  <= 1'b0;
            end
        end
    end

    // 每200ms产生一个脉冲
    assign key_add_long = long_flag & (repeat_cnt == 5'd0);

    // ---- 模式键长按检测（用于特殊功能，如快速复位）----
    reg [9:0] mode_long_cnt;
    always @(posedge clk_100hz or negedge rst_n) begin
        if (!rst_n)
            mode_long_cnt <= 10'd0;
        else if (!sync2[0])
            mode_long_cnt <= (mode_long_cnt < 10'd200) ?
                              mode_long_cnt + 1'b1 : 10'd200;
        else
            mode_long_cnt <= 10'd0;
    end

    assign key_mode_long = (mode_long_cnt == 10'd200);

endmodule
