module dynamic_scan (
    input clk,
    output reg [2:0] sel,
    output reg ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8
);

// 初始化选择信号
initial begin
    sel = 3'b000;
    {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11111110;
end

// 动态扫描逻辑
always @(posedge clk) begin
    // 更新选择信号
    if (sel == 3'b111)
        sel <= 3'b000;
    else
        sel <= sel + 1'b1;
    
    // 根据选择信号更新位选
    case(sel)
        3'b000: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11111110;
        3'b001: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11111101;
        3'b010: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11111011;
        3'b011: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11110111;
        3'b100: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11101111;
        3'b101: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11011111;
        3'b110: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b10111111;
        3'b111: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b01111111;
        default: {ds1, ds2, ds3, ds4, ds5, ds6, ds7, ds8} = 8'b11111111;
    endcase
end

endmodule
