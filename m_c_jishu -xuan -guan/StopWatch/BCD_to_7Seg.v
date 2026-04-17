module BCD_to_7Seg(en,data,dp,a,b,c,d,e,f,g,h);
input en,dp;
input [3:0]data;
output reg a,b,c,d,e,f,g,h;
always @(*)
    begin
	 if(dp==1'b1)
	     h=1'b1;
	 else
	     h=1'b0;
	 if(en==1'b0)
	     {a,b,c,d,e,f,g}=7'b0000000;
	 else
	     case(data)
		    4'b0000:{a,b,c,d,e,f,g}=7'b1111110;
			 4'b0001:{a,b,c,d,e,f,g}=7'b0110000;
			 4'b0010:{a,b,c,d,e,f,g}=7'b1101101;
			 4'b0011:{a,b,c,d,e,f,g}=7'b1111001;
			 4'b0100:{a,b,c,d,e,f,g}=7'b0110011;
			 4'b0101:{a,b,c,d,e,f,g}=7'b1011011;
			 4'b0110:{a,b,c,d,e,f,g}=7'b1011111;
			 4'b0111:{a,b,c,d,e,f,g}=7'b1110000;
			 4'b1000:{a,b,c,d,e,f,g}=7'b1111111;
			 4'b1001:{a,b,c,d,e,f,g}=7'b1111011;
			 4'b1111:{a,b,c,d,e,f,g}=7'b0000001;
			 default:{a,b,c,d,e,f,g}=7'b0000000;
			endcase
	end
endmodule
