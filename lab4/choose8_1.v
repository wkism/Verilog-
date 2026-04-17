module choose8_1(
input en,
    input [2:0] sel,
    input [3:0] data1,
    input [3:0] data2,
    output reg [3:0] data
);

// 显示序列：2 4 0 7 1 0 data1 data2
always @(*) begin
  if(en)
    case(sel)
        3'b000: data = 4'd2;  // 第1位：2
        3'b001: data = 4'd4;  // 第2位：4
        3'b010: data = 4'd0;  // 第3位：0
        3'b011: data = 4'd7;  // 第4位：7
        3'b100: data = 4'd1;  // 第5位：1
        3'b101: data = 4'd0;  // 第6位：0
        3'b110: data = data1; // 第7位：data1
        3'b111: data = data2; // 第8位：data2
        default: data = 4'd0;
    endcase
end

endmodule
