module system_ctrl(
	input CLK_50M,
	input RST_N,  
	output wire LIFT_RST_N
);
//-----------------------
//  Delay 100ms  for  steady  state
reg [22:0] cnt;
always@(posedge CLK_50M or negedge RST_N)
begin
	if(!RST_N)
			cnt<=0;
	else
		begin
		if(cnt<23'd50_00000)
			cnt<=cnt+1'b1;
		else
			cnt<=cnt;
		end
end

reg    rst_nro;
reg    res_nr1;
always@(posedge CLK_50M or negedge RST_N)
begin
	if(!RST_N) begin
		rst_nro<=0;
		res_nr1<=0;
		end
	else if(cnt==23'd50_00000) begin
		rst_nro<=1;
		res_nr1<=rst_nro;
		end
	else
		begin
      rst_nro<=0;
      res_nr1<=0;
		end
end
assign LIFT_RST_N=res_nr1;
endmodule