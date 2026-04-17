module counter_74LS163 (
    input wire clk,          // 时钟信号
    input wire clear,        // 同步清零（低电平有效）
    input wire load,       // 同步置数（低电平有效）
    input wire [3:0] data,   // 并行数据输入
    output reg [3:0] q,      // 计数器输出
    output wire rco          // 进位输出
);

// 进位输出逻辑：当计数器为15且ent=1时产生进位
assign rco = (q == 8'd100) ;

// 计数器主体逻辑
always @(posedge clk) begin
    if (clear == 1'b1) begin
        // 同步清零
        q <= 4'b0000;
    end else if (load == 1'b1) begin
        // 同步置数
        q <= data;
    end else       q <= q + 1'b1;   // 计数使能（两个使能都有效时计数）
     end

endmodule
