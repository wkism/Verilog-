module ram(write,addr,en,data);
input [3:0]write;//写入数据
input [2:0]addr;//地址
input en;  //使能信号：0为写入，1为读取
output [3:0]data;  //读出的数据，传入下一个模块
reg [3:0]data;
reg [3:0] ram_array[7:0]; //寄存器数组
always @(write,addr)
    begin
	 if(en)
        ram_array[addr]<=write;  //写入
	 else data<=ram_array[addr];  //读出
	 end
endmodule
	  