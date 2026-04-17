module counter60_pack(clk,clear,en,Q_L,Q_H,rco);
input clk,clear,en;
output reg [3:0]Q_L;
output reg [3:0]Q_H;
output reg rco;


// 计数器主体逻辑
always @(posedge clk) begin
    if(!clear) begin
	     Q_L<=4'b0;
		  Q_H<=4'b0;
		  rco<=1'b0;
	 end else if(en)begin
	     if(Q_L==4'd9)begin   
		      Q_L<=4'b0;
				if(Q_H==4'd5)begin
				    Q_H<=4'b0;
					 rco<=1'b1;
		  end else begin
		      Q_H<=Q_H+1'b1;
				rco<=1'b0;
				end
	 end else begin
	     Q_L<=Q_L+1'b1;
		  rco<=1'b0;
		  end
		end
		
end

endmodule
