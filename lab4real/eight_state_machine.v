module eight_state_machine(input clk,reset,output reg [7:0]out);
reg [2:0]state;
parameter s0=3'b0,s1=3'b001,s2=3'b010,s3=3'b011,s4=3'b100,s5=3'b101,s6=3'b110,s7=3'b111;
always @(state)begin
    case(state)
	     s0:out<=8'b01111111;
		  s1:out<=8'b10111111;
		  s2:out<=8'b11011111;
		  s3:out<=8'b11101111;
		  s4:out<=8'b11110111;
		  s5:out<=8'b11111011;
		  s6:out<=8'b11111101;
		  s7:out<=8'b11111110;
	 endcase
	 end
always @(posedge clk, posedge reset)begin
    if(reset)  state<=3'b0;
	 else
	     case(state)
		      s0:state<=s1;
				s1:state<=s2;
				s2:state<=s3;
				s3:state<=s4;
				s4:state<=s5;
				s5:state<=s6;
				s6:state<=s7;
				s7:state<=s0;
			endcase
		end
endmodule
