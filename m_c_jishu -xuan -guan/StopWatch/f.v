module f(clk_50mhz,rst,clk_1hz,clk_10hz,clk_100hz,clk_1khz);

input clk_50mhz,rst;
output clk_1hz,clk_10hz,clk_100hz,clk_1khz;
reg clk_1hz,clk_10hz,clk_100hz,clk_1khz;
reg[63:0] cout1,cout2,cout3,cout4;

parameter n1=50000000,n2=5000000,n3=500000,n4=50000;
//parameter n1=80,n2=40,n3=20,n4=10;

always@(posedge clk_50mhz)begin
if(!rst)begin
cout1=0;
cout2=0;
cout3=0;
cout4=0;

clk_1hz=0;
clk_10hz=0;
clk_100hz=0;
clk_1khz=0;
end
else begin

if(cout1<n1/2-1)
cout1<=cout1+1;
else begin
cout1=0;
clk_1hz=~clk_1hz;
end

if(cout2<n2/2-1)
cout2<=cout2+1;
else begin
cout2=0;
clk_10hz=~clk_10hz;
end

if(cout3<n3/2-1)
cout3<=cout3+1;
else begin
cout3=0;
clk_100hz=~clk_100hz;
end

if(cout4<n4/2-1)
cout4<=cout4+1;
else begin
cout4=0;
clk_1khz=~clk_1khz;
end
end
end
endmodule
