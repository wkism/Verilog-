module RAM(clk,rst_n,data,write,loct,out);

input clk,write,rst_n;
input [31:0]data;
input [2:0]loct;
output out;
reg [31:0]out;
reg [31:0]mem1,mem2,mem3,mem4,mem5,mem6,mem7,mem8;


always @(posedge clk)
begin
if(~rst_n)begin
mem1<=0;
mem2<=0;
mem3<=0;
mem4<=0;
mem5<=0;
mem6<=0;
mem7<=0;
mem8<=0;
end
else if(write)
case(loct)
3'b000: mem1<=data;
3'b001: mem2<=data;
3'b010: mem3<=data;
3'b011: mem4<=data;
3'b100: mem5<=data;
3'b101: mem6<=data;
3'b110: mem7<=data;
3'b111: mem8<=data;
endcase
else
case(loct)
3'b000: out<=mem1;
3'b001: out<=mem2;
3'b010: out<=mem3;
3'b011: out<=mem4;
3'b100: out<=mem5;
3'b101: out<=mem6;
3'b110: out<=mem7;
3'b111: out<=mem8;
endcase
end
endmodule
