module frequency_divider(sys_clk, rst_n,clk_out);
    input sys_clk,rst_n;          // 50MHz输入时钟
    output reg clk_out;     // 1kHz输出时钟
    
    reg [26:0] cnt;         // 16位计数器
    
	parameter N=3;
    initial begin
        cnt = 0;
        clk_out = 0;
    end
    always @(posedge sys_clk) begin
	 if(rst_n)begin
        if (cnt < N - 1) begin
            cnt <= cnt + 1'b1;
        end else begin
            cnt <= 16'b0;
            clk_out <= ~clk_out;
        end
    end
	 end
endmodule