`timescale 1ns/1ps
module tb_top_counter_display();
    reg clk, clr_n, ld_n, enp, ent, en;
    reg [3:0] data;
    wire [3:0] count_out;
    wire rco, a, b, c, d, e, f, g, sel;
    
    // 实例化顶层模块
    top uut (
        .clk(clk),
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
        .sel(sel)
    );
    
    // 生成时钟信号（50MHz）
    always #10 clk = ~clk;
    
    initial begin
        // 初始化信号
        clk = 0;
        clr_n = 1;
        ld_n = 1;
        enp = 0;
        ent = 0;
        data = 4'b0000;
        en = 0;  // 使能数码管显示
        #10
        // 测试序列
        #20 clr_n = 0;  // 同步清零
        #20 clr_n = 1;
        
        #20 data = 4'b0101;  // 置数测试
        ld_n = 0;
        #20 ld_n = 1;
        
        #20 enp = 1; ent = 1;  // 开始计数
        
        #320;
        
        // 测试数码管使能
        #20 en = 1;  // 熄灭数码管
        #40 en = 0;  // 重新点亮数码管
        
        #100;
        $finish;
    end
    
    
endmodule