`timescale 1ns/1ns

module tb_top_frequency_divider;

// 输入信号
reg clk_50mhz;
reg rst;
reg clr_n;
reg ld_n;
reg enp;
reg ent;
reg [3:0] data;
reg en;

// 输出信号
wire [3:0] count_out;
wire rco;
wire a, b, c, d, e, f, g;
wire sel;
wire led_10hz, led_100hz, led_1khz;

// 实例化被测模块 - 使用传统的端口连接方式
top_frequency_divider uut (
    .clk_50mhz(clk_50mhz),
    .rst(rst),
    .clr_n(clr_n),
    .ld_n(ld_n),
    .enp(enp),
    .ent(ent),
    .data(data),
    .en(en),
    .count_out(count_out),
    .rco(rco),
    .a(a),
    .b(b),
    .c(c),
    .d(d),
    .e(e),
    .f(f),
    .g(g),
    .sel(sel),
    .led_10hz(led_10hz),
    .led_100hz(led_100hz),
    .led_1khz(led_1khz)
);

// 覆盖分频参数用于仿真
defparam uut.div_1hz.N = 1000;
defparam uut.div_10hz.N = 100;  
defparam uut.div_100hz.N = 10;
defparam uut.div_1khz.N = 5;

// 50MHz时钟生成：周期20ns
always #10 clk_50mhz = ~clk_50mhz;

// 主测试序列
initial begin
    // 初始化VCD波形文件
    $dumpfile("simulation_waveform.vcd");
    $dumpvars(0, tb_top_frequency_divider);
    
    // 初始化所有输入信号
    initialize_all();
    
    $display("=== 开始仿真 ===");
    $display("时间: 0ns - 初始化完成");
    
    // 📍 阶段1：复位阶段 (0-500ns)
    $display("=== 阶段1：系统复位测试 (0-500ns) ===");
    #500;
    
    // 📍 阶段2：正常计数阶段 (500-5000ns)
    $display("=== 阶段2：正常计数测试 (500-5000ns) ===");
    set_normal_counting(4'b0000);
    #4500;
    
    // 📍 阶段3：置数测试阶段 (5000-7000ns)
    $display("=== 阶段3：同步置数测试 (5000-7000ns) ===");
    set_load_data(4'b1010);  // 置数为10
    #2000;
    
    // 📍 阶段4：继续计数阶段 (7000-12000ns)
    $display("=== 阶段4：置数后计数测试 (7000-12000ns) ===");
    set_normal_counting(4'b1010);
    #5000;
    
    // 📍 阶段5：清零测试阶段 (12000-14000ns)
    $display("=== 阶段5：同步清零测试 (12000-14000ns) ===");
    set_clear();
    #2000;
    
    // 📍 阶段6：计数禁用测试 (14000-16000ns)
    $display("=== 阶段6：计数禁用测试 (14000-16000ns) ===");
    set_count_disable();
    #2000;
    
    // 📍 阶段7：最终计数阶段 (16000-20000ns)
    $display("=== 阶段7：重新使能计数测试 (16000-20000ns) ===");
    set_normal_counting(4'b0000);
    #4000;
    
    // 仿真结束
    $display("=== 仿真完成 ===");
    $display("计数器最终值: %b", count_out);
    $display("LED状态 - 10Hz: %b, 100Hz: %b, 1KHz: %b", led_10hz, led_100hz, led_1khz);
    $finish;
end

// 任务定义：初始化所有信号
task initialize_all;
begin
    clk_50mhz = 0;
    rst = 0;
    clr_n = 0;
    ld_n = 0;
    enp = 0;
    ent = 0;
    en = 0;
    data = 4'b0000;
end
endtask

// 任务定义：设置正常计数模式
task set_normal_counting;
input [3:0] d;
begin
    rst = 1;
    clr_n = 1;
    ld_n = 1;
    enp = 1;
    ent = 1;
    en = 1;
    data = d;
end
endtask

// 任务定义：测试置数功能
task set_load_data;
input [3:0] load_data;
begin
    rst = 1;
    clr_n = 1;
    ld_n = 0;  // 置数有效
    enp = 1;
    ent = 1;
    en = 1;
    data = load_data;
end
endtask

// 任务定义：测试清零功能
task set_clear;
begin
    rst = 1;
    clr_n = 0;  // 清零有效
    ld_n = 1;
    enp = 1;
    ent = 1;
    en = 1;
    data = 4'b1010;
end
endtask

// 任务定义：禁用计数功能
task set_count_disable;
begin
    rst = 1;
    clr_n = 1;
    ld_n = 1;
    enp = 0;  // 计数禁用
    ent = 0;  // 计数禁用
    en = 1;
    data = 4'b0000;
end
endtask

// 监控计数器值变化
always @(posedge uut.clk_1hz) begin
    $display("时间: %t ns - 1Hz时钟上升沿，计数器值: %d", $time, count_out);
end

// 监控LED信号变化
always @(posedge led_1khz) begin
    $display("时间: %t ns - 1KHz LED 上升沿", $time);
end

always @(posedge led_100hz) begin
    $display("时间: %t ns - 100Hz LED 上升沿", $time);
end

always @(posedge led_10hz) begin
    $display("时间: %t ns - 10Hz LED 上升沿", $time);
end

endmodule