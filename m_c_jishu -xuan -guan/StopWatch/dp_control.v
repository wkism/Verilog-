module dp_control(data_sel,mode,bit_en,bit_dp);
input [2:0]data_sel;
input [1:0]mode;
output reg bit_en,bit_dp;
always @(data_sel,mode)
begin
if(mode==2'b00||mode==2'b01)
begin
    if(data_sel==3'b000||data_sel==3'b101||data_sel==3'b011)
	     bit_dp=1'b1;
	 else
	     bit_dp=1'b0;
    if(data_sel==3'b111)
	     bit_en=1'b0;
	 else
	     bit_en=1'b1;
		  end
if(mode==2'b10)
 begin
   bit_en=1'b1;
	bit_dp=1'b0;
 end
if(mode==2'b11)
    begin
	 bit_en=1'b1;
	 if(data_sel==3'b101||data_sel==3'b011)
	     bit_dp=1'b1;
	 else
	     bit_dp=1'b0;
	 end
end
endmodule

    