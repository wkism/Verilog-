module button_debounce_1015(
    input clk_xkn,          // 系统时钟
    input button_in_xkn,    // 按键输入
    output reg button_ed_xkn  // 消抖后的按键信号
);

// 参数定义
localparam DEBOUNCE_TIME = 21'd4;  // 20ms消抖时间21'd1_000_000
localparam COUNTER_WIDTH = 21;             // 计数器位宽

// 内部信号定义
reg [1:0] sync_register;                   // 两级同步寄存器
reg stable_state;                          // 稳定后的按键状态
reg [COUNTER_WIDTH-1:0] count_value;       // 消抖计数器

// 同步输入信号
always @(posedge clk_xkn) begin
    sync_register <= {sync_register[0], button_in_xkn};
end

// 按键状态稳定检测
always @(posedge clk_xkn) begin
    if (sync_register[1] != stable_state) begin
        if (count_value < DEBOUNCE_TIME) begin
            count_value <= count_value + 1;
        end else begin
            stable_state <= sync_register[1];
            count_value <= 0;
        end
    end else begin
        count_value <= 0;
    end
end

// 输出稳定状态
always @(posedge clk_xkn) begin
    button_ed_xkn <= stable_state;
end

endmodule