module frequency_divider(clk_50mhz, rst, clk_out);
    input clk_50mhz, rst;     // clk_50mhz: 50MHz输入时钟, rst: 复位信号
    output clk_out;           // clk_5hz: 5Hz输出时钟
    
    reg clk_out;              // 输出时钟寄存器
    reg [31:0] cnt1;          // 32位计数器，用于分频计数
    
    // 分频参数定义
    //parameter N = 10000000; // 实际分频系数：50MHz ÷ 5Hz = 10,000,000
    parameter N = 10;         // 仿真分频系数：为节省仿真时间使用较小的值
                              // 仿真通过后需要注释本行，取消上一行注释
    
    always @ (posedge clk_50mhz)  // 在50MHz时钟的每个上升沿触发
        if(! rst)  // 复位信号为低电平时，执行复位操作
            begin
                cnt1 <= 1'b0;      // 计数器清零
                clk_out <= 1'b0;   // 输出时钟清零
            end
        else  // 正常工作时
            if (cnt1 < N/2-1)      // 计数器未达到半个周期
                cnt1 <= cnt1 + 1'b1;  // 计数器加1
            else  // 计数器达到半个周期时
                begin
                    cnt1 <= 1'b0;      // 计数器清零，重新开始计数
                    clk_out <= ~clk_out;  // 翻转输出时钟，产生分频后的时钟信号
                end

endmodule