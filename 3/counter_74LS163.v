module counter_74LS163 (
    input wire clk,          // 时钟信号
    input wire clr_n,        // 同步清零（低电平有效）
    input wire ld_n,       // 同步置数（低电平有效）
    input wire enp,          // 计数使能P
    input wire ent,          // 计数使能T
    input wire [3:0] data,   // 并行数据输入
    output reg [3:0] q,      // 计数器输出
    output wire rco          // 进位输出
);

// 进位输出逻辑：当计数器为15且ent=1时产生进位
assign rco = (q == 4'b1111) & ent;

// 计数器主体逻辑
always @(posedge clk) begin
    if (clr_n == 1'b0) begin
        // 同步清零
        q <= 4'b0000;
    end else if (ld_n == 1'b0) begin
        // 同步置数
        q <= data;
    end else if (enp & ent) begin
        // 计数使能（两个使能都有效时计数）
        q <= q + 1'b1;
    end
    // 其他情况下保持当前值
end

endmodule
