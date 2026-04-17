module many_frequency_divider(
    input clk_50mhz,
    input rst,
    output clk_1hz,
    output clk_10hz, 
    output clk_100hz,
    output clk_1khz
);

// 仿真参数
parameter N_1HZ   = 16;  // 50MHz → 500KHz (实际应为50,000,000)
parameter N_10HZ  = 8;   // 50MHz → 5MHz (实际应为5,000,000)  
parameter N_100HZ = 4;    // 50MHz → 10MHz (实际应为500,000)
parameter N_1KHZ  = 2;    // 50MHz → 25MHz (实际应为50,000)

// 实际分频系数
 /*parameter N_1HZ   = 50000000;  // 50MHz → 1Hz
 parameter N_10HZ  = 5000000;   // 50MHz → 10Hz
 parameter N_100HZ = 500000;    // 50MHz → 100Hz
 parameter N_1KHZ  = 50000;     // 50MHz → 1KHz*/

// 分频器实例化 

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
    .clk_out(clk_10hz)
);

// 100Hz分频器 
frequency_divider #(.N(N_100HZ)) div_100hz(
    .clk_50mhz(clk_50mhz),
    .rst(rst), 
    .clk_out(clk_100hz)
);

// 1KHz分频器 
frequency_divider #(.N(N_1KHZ)) div_1khz(
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clk_out(clk_1khz)
);

endmodule