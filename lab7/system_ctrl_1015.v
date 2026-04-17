module system_ctrl_1015(
	input CLK_50M_yy,
	input RST_N_yy,  
	output wire LIFT_RST_N_yy
);
//-----------------------
//  Delay 100ms  for  steady  state
reg [22:0] cnt_yy;
always@(posedge CLK_50M_yy or negedge RST_N_yy)
begin
	if(!RST_N_yy)
			cnt_yy<=0;
	else
		begin
		if(cnt_yy<23'd50_00000)
			cnt_yy<=cnt_yy+1'b1;
		else
			cnt_yy<=cnt_yy;
		end
end

reg    rst_nro_yy;
reg    res_nr1_yy;
always@(posedge CLK_50M_yy or negedge RST_N_yy)
begin
	if(!RST_N) begin
		rst_nro_yy<=0;
		res_nr1_yy<=0;
		end
	else if(cnt_yy==23'd50_00000) begin
		rst_nro_yy<=1;
		res_nr1_yy<=rst_nro_yy;
		end
	else
		begin
      rst_nro_yy<=0;
      res_nr1_yy<=0;
		end
end
assign LIFT_RST_N_yy=res_nr1_yy;
endmodule
