module top(
    input wire clk,          // 时钟信号
    input wire clr_n,        // 同步清零（低电平有效）
    input wire ld_n,         // 同步置数（低电平有效）
    input wire enp,          // 计数使能P
    input wire ent,          // 计数使能T
    input wire [3:0] data,   // 并行数据输入
    input wire en,       // 数码管使能信号
    output wire [3:0] count_out, // 计数器输出（可选）
    output wire rco,         // 进位输出
    output wire a, b, c, d, e, f, g,  // 七段数码管段选
    output wire sel          // 数码管位选
);

// 内部连线
wire [3:0] counter_q;

// 实例化计数器模块
counter_74LS163 i1(
    .clk(clk),
    .clr_n(clr_n),
    .ld_n(ld_n),
    .enp(enp),
    .ent(ent),
    .data(data),
    .q(counter_q),
    .rco(rco)
);

// 实例化七段数码管显示模块
seg_7 i2(
    .en(en),
    .data(counter_q),
    .a(a),
    .b(b),
    .c(c),
    .d(d),
    .e(e),
    .f(f),
    .g(g),
    .sel(sel)
);

assign count_out=counter_q;

endmodule
