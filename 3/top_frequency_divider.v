module top_frequency_divider(
    input clk_50mhz,        // 50MHz输入时钟
    input rst,              // 全局复位
    input clr_n,            // 计数器同步清零
    input ld_n,             // 计数器同步置数
    input enp,              // 计数器使能P
    input ent,              // 计数器使能T
    input [3:0] data,       // 计数器并行数据输入
    input en,               // 数码管使能信号
    output [3:0] count_out, // 计数器输出值
    output rco,             // 计数器进位输出
    output a, b, c, d, e, f, g,  // 七段数码管段选信号
    output sel,             // 数码管位选信号
    output led_10hz,        // 10Hz LED显示
    output led_100hz,       // 100Hz LED显示  
    output led_1khz         // 1KHz LED显示
);

wire clk_1hz;

// 仿真参数（快速仿真）
parameter N_1HZ   = 16;   
parameter N_10HZ  = 8;    
parameter N_100HZ = 4;    
parameter N_1KHZ  = 2;    

// 正常参数（实际分频）
// parameter N_1HZ   = 50000000;  // 50MHz → 1Hz
// parameter N_10HZ  = 5000000;   // 50MHz → 10Hz
// parameter N_100HZ = 500000;    // 50MHz → 100Hz
// parameter N_1KHZ  = 50000;     // 50MHz → 1KHz

//  分频器实例化

// 1Hz分频器
frequency_divider #(.N(N_1HZ)) div_1hz(
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clk_out(clk_1hz)
);

// 10Hz分频器
frequency_divider #(.N(N_10HZ)) div_10hz(
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clk_out(led_10hz)
);

// 100Hz分频器
frequency_divider #(.N(N_100HZ)) div_100hz(
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clk_out(led_100hz)
);

// 1KHz分频器
frequency_divider #(.N(N_1KHZ)) div_1khz(
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clk_out(led_1khz)
);

// 计数器系统实例化 - 使用1Hz作为时钟
top counter_system(
    .clk(clk_1hz),
    .clr_n(clr_n),
    .ld_n(ld_n),
    .enp(enp),
    .ent(ent),
    .data(data),
    .en(en),
    .count_out(count_out),
    .rco(rco),
    .a(a), .b(b), .c(c), .d(d), .e(e), .f(f), .g(g),
    .sel(sel)
);

endmodule