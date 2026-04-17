module key_scanner_1015(
    input              CLK_50M_yy,
    input              RST_N_yy,
    input [9:0] key_in_yy,        // 10个按键输入
    output reg [4:0] keyvalue_yy, // 5位编码的键值输出
    output reg keyfinish_yy       // 按键按下标志
);

// 时序电路：用于生成键值编码
always @(posedge CLK_50M_yy or negedge RST_N_yy) begin
    if (!RST_N_yy) begin
        keyvalue_yy <= 5'b00000;  // 初始化键值为00000
        keyfinish_yy <= 1'b0;      // 初始化按键完成标志为低
    end 
    else begin
        // 根据按键的状态生成对应的键值编码
        case(key_in_yy)
            10'b1111111110: keyvalue_yy <= 5'b00001; // 第1个按键
            10'b1111111101: keyvalue_yy <= 5'b00010; // 第2个按键
            10'b1111111011: keyvalue_yy <= 5'b00011; // 第3个按键
            10'b1111110111: keyvalue_yy <= 5'b00100; // 第4个按键
            10'b1111101111: keyvalue_yy <= 5'b00101; // 第5个按键
            10'b1111011111: keyvalue_yy <= 5'b00110; // 第6个按键
            10'b1110111111: keyvalue_yy <= 5'b00111; // 第7个按键
            10'b1101111111: keyvalue_yy <= 5'b01000; // 第8个按键
            10'b1011111111: keyvalue_yy <= 5'b01001; // 第9个按键
            10'b0111111111: keyvalue_yy <= 5'b01010; // 第10个按键
            default: keyvalue_yy <= 5'b00000;         // 如果没有按键按下，维持当前值
        endcase

        // 如果有按键按下，设置keyfinish为高
        if (key_in_yy != 10'b1111111111) 
            keyfinish_yy <= 1'b1;
        else
            keyfinish_yy <= 1'b0;
    end
end

endmodule
