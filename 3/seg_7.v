module seg_7(en,data,a,b,c,d,e,f,g,sel);
input en;                        
input [3:0]data;                // 4位二进制输入数据
output a,b,c,d,e,f,g;           // 七段数码管的7个段控制信号
output sel;                     // 数码管选择信号

reg a,b,c,d,e,f,g;              
assign sel=1'b0;                // 选择特定的数码管

always @(*)                    
    begin
    if(en)                      // 如果使能信号为高
        {a,b,c,d,e,f,g}=7'b00000000;  // 关闭所有段（数码管不显示）
    else                        // 使能信号为低，正常显示
        case(data)              // 根据输入数据选择显示内容
        4'b0000:{a,b,c,d,e,f,g}=7'b11111110;  // 显示数字0
        4'b0001:{a,b,c,d,e,f,g}=7'b01100000;  // 显示数字1
        4'b0010:{a,b,c,d,e,f,g}=7'b11010101;  // 显示数字2
        4'b0011:{a,b,c,d,e,f,g}=7'b11110011;  // 显示数字3
        4'b0100:{a,b,c,d,e,f,g}=7'b01110011;  // 显示数字4
        4'b0101:{a,b,c,d,e,f,g}=7'b10110111;  // 显示数字5
        4'b0110:{a,b,c,d,e,f,g}=7'b10111111;  // 显示数字6
        4'b0111:{a,b,c,d,e,f,g}=7'b11110000;  // 显示数字7
        4'b1000:{a,b,c,d,e,f,g}=7'b11111111;  // 显示数字8
        4'b1001:{a,b,c,d,e,f,g}=7'b11110111;  // 显示数字9
        default:{a,b,c,d,e,f,g}=7'b00000000;  // 全灭
		  endcase
    end
endmodule