module system_debounce_1015(
    input clk_xkn,          // 50MHz时钟
    input rst_n_xkn,        // 低电平复位（0=复位，1=运行）
    output reg sys_rst_n_xkn  //0=系统复位
);

// 参数定义
parameter DELAY_TIME = 23'd5_000_000;   // 100ms延时时间 
parameter COUNTER_WIDTH = 23;

// 内部信号定义
reg [COUNTER_WIDTH-1:0] delay_counter;  // 延时计数器

always @(posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn) begin
        delay_counter <= 0;
    end else begin
        if (delay_counter < DELAY_TIME) begin
            delay_counter <= delay_counter + 1;
        end
    end
end

reg sys_rst_n_xkn_pre;  // 第一级输出

always @(posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn) begin
        sys_rst_n_xkn_pre <= 1'b0;
        sys_rst_n_xkn <= 1'b0;
    end else begin
        // 第一级输出
        if (delay_counter == DELAY_TIME) begin
            sys_rst_n_xkn_pre <= 1'b1;
        end else begin
            sys_rst_n_xkn_pre <= 1'b0;
        end
        
        // 第二级同步输出
        sys_rst_n_xkn <= sys_rst_n_xkn_pre;
    end
end
endmodule