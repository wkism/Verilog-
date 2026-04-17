module key_scanner_1015(
    input sys_clk_yy,          // 系统时钟
    input [9:0] key_in_yy,     // 10键输入
    output reg [4:0] keyvalue_yy, // 键值编码
    output reg flag_yy          // 按键标志
);

// 优先级编码逻辑
always @(posedge sys_clk_yy) begin
    casex (key_in_yy)
        10'b1111111110: keyvalue_yy = 5'b00001; // 键1
        10'b1111111101: keyvalue_yy = 5'b00010; // 键2
        10'b1111111011: keyvalue_yy = 5'b00011; // 键3
        10'b1111110111: keyvalue_yy = 5'b00100; // 键4
        10'b1111101111: keyvalue_yy = 5'b00101; // 键5
        10'b1111011111: keyvalue_yy = 5'b00110; // 键6
        10'b1110111111: keyvalue_yy = 5'b00111; // 键7
        10'b1101111111: keyvalue_yy = 5'b01000; // 键8
        10'b1011111111: keyvalue_yy = 5'b01001; // 键9
        10'b0111111111: keyvalue_yy = 5'b01010; // 键10
        default: keyvalue_yy = 5'b00000;        // 无按键
    endcase
    
    // 按键标志
    flag_yy = (key_in_yy != 10'b1111111111);
end

endmodule