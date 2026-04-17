module bus_selector(
    input  [31:0] a,        // 秒表输出数据（低24位为时间，高8位预留）
    input  [31:0] b,        // 存储器输出数据
    input  [31:0] c,        // 时钟输出数据（原8位有效）
    input  [31:0] d,        // 日期输出数据（原8位有效）
    input  [3:0]  saved_num, // 秒表已存储分段数
    input  [3:0]  cur_num,   // 回看当前记录序号
    input  [1:0]  sel,       // 选择控制信号
    output [31:0] y         // 拼接后输出数据
);

reg [31:0] y_reg;
assign y = y_reg;

always @(*) begin
    case(sel)
        2'b00: begin 
            y_reg = {saved_num, a[27:0]};
        end
        2'b01: begin 
            y_reg = {cur_num, b[27:0]};
        end
        2'b10: begin
            y_reg = c;
        end
        2'b11: begin 
            y_reg = d;
        end
        default: y_reg = 32'd0;
    endcase
end

endmodule