module dynamic_scan(clk,data,rst_n,digit_sel,digit7,digit6,digit5,digit4,digit3,digit2,digit1,digit0,data_sel);
input clk;
input [31:0]data;
input rst_n;
output reg [7:0]digit_sel;
output reg [3:0]digit0,digit1,digit2,digit3,digit4,digit5,digit6,digit7;
output reg [2:0]data_sel;
always @(posedge clk) begin
    digit0=data[3:0];
    digit1=data[7:4];
    digit2=data[11:8];
    digit3=data[15:12];
    digit4=data[19:16];
    digit5=data[23:20];
    digit6=data[27:24];
    digit7=data[31:28];
    
    if(!rst_n) begin
        digit_sel <= 8'b11111110;  // 选择第0位
        data_sel <= 3'b000;        // 重置计数器
    end
    else begin
        // 更新选择信号
        if (data_sel == 3'b111)
            data_sel <= 3'b000;
        else
            data_sel <= data_sel + 1'b1;
        
        // 根据选择信号更新位选
        case(data_sel)
            3'b000: digit_sel <= 8'b11111110;
            3'b001: digit_sel <= 8'b11111101;
            3'b010: digit_sel <= 8'b11111011;
            3'b011: digit_sel <= 8'b11110111;
            3'b100: digit_sel <= 8'b11101111;
            3'b101: digit_sel <= 8'b11011111;
            3'b110: digit_sel <= 8'b10111111;
            3'b111: digit_sel <= 8'b01111111;
            default: digit_sel <= 8'b11111111;
        endcase
    end
end
endmodule
