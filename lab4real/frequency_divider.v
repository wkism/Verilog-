module frequency_divider(sys_clk, clk_out);
    input sys_clk;          // 50MHz输入时钟
    output reg clk_out;     // 1kHz输出时钟
    
    reg [24:0] cnt;         // 16位计数器
    
    // 分频参数：50MHz / 1kHz / 2 = 25000
    //parameter N = 25000000;
	parameter N=4;
    initial begin
        cnt = 0;
        clk_out = 0;
    end
    always @(posedge sys_clk) begin
        if (cnt < N - 1) begin
            cnt <= cnt + 1'b1;
        end else begin
            cnt <= 24'b0;
            clk_out <= ~clk_out;
        end
    end
endmodule