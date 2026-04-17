module move_tb;
    reg sys_clk;
    reg en;
    reg [3:0] data1, data2;
    wire ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8;
    wire a, b, c, d, e, f, g;
    
    // 实例化被测模块
    move uut(
        .sys_clk(sys_clk),
        .en(en),
        .data1(data1),
        .data2(data2),
        .ds1(ds1),
        .ds2(ds2),
        .ds3(ds3),
        .ds4(ds4),
        .ds5(ds5),
        .ds6(ds6),
        .ds7(ds7),
        .ds8(ds8),
        .a(a), .b(b), .c(c), .d(d), .e(e), .f(f), .g(g)
    );
    
    // 50MHz时钟生成
    initial begin
        sys_clk = 0;
        forever #10 sys_clk = ~sys_clk;
    end
    
    // 测试序列
    initial begin
        // 初始化
        en = 0;
        data1 = 4'd0;
        data2 = 4'd0;
        
        #100;
        
        // 测试1: 使能系统
        $display("=== 测试1: 使能系统 ===");
        en = 1;
        data1 = 4'd5;
        data2 = 4'd3;
        
        #1000000;  // 观察1ms
        
        // 测试2: 改变数据
        $display("=== 测试2: 改变数据 ===");
        data1 = 4'd8;
        data2 = 4'd1;
        
        #1000000;
        
        // 测试3: 禁用系统
        $display("=== 测试3: 禁用系统 ===");
        en = 0;
        
        #1000000;
        
        // 测试4: 重新使能
        $display("=== 测试4: 重新使能 ===");
        en = 1;
        data1 = 4'd9;
        data2 = 4'd2;
        
        #1000000;
        
        $display("=== 测试完成 ===");
        $finish;
    end
    
    // 监控输出
    initial begin
        $monitor("时间: %t | 使能: %b | 数据1: %d | 数据2: %d | 段选: %b%b%b%b%b%b%b | 位选: %b%b%b%b%b%b%b%b",
                $time, en, data1, data2, a, b, c, d, e, f, g, 
                ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8);
    end
    
    // 波形保存
    initial begin
        $dumpfile("move_simulation.vcd");
        $dumpvars(0, move_tb);
    end
    
endmodule