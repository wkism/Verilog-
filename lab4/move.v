module move(
    input sys_clk,           // 系统时钟 (50MHz)
    input en,                // 使能信号
    input [3:0] data1,       // 数据输入1
    input [3:0] data2,       // 数据输入2
    output ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8,  // 数码管位选
    output a, b, c, d, e, f, g                       // 数码管段选
);

// 内部信号定义
wire clk_out;               // 1kHz时钟
wire [2:0] sel;             // 扫描选择信号（从dynamic_scan输出）
wire [3:0] data;            // 选择后的数据

// 1kHz分频器实例 - 用于动态扫描
frequency_divider freq_div_1k(
    .sys_clk(sys_clk),
    .clk_out(clk_out)
);

// 动态扫描控制器实例
dynamic_scan scanner(
    .clk(clk_out),
    .sel(sel),              // sel是输出信号
    .ds1(ds1),
    .ds2(ds2),
    .ds3(ds3),
    .ds4(ds4),
    .ds5(ds5),
    .ds6(ds6),
    .ds7(ds7),
    .ds8(ds8)
);

// 数据选择器实例
choose8_1 data_selector(
    .en(en),
    .data1(data1),
    .data2(data2),
    .sel(sel),              // sel作为输入连接到choose8_l
    .data(data)
);

// 七段数码管译码器实例
seg_7 segment_decoder(
    .data(data),
    .a(a),
    .b(b),
    .c(c),
    .d(d),
    .e(e),
    .f(f),
    .g(g)
);

endmodule