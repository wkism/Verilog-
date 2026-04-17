module state_machine (
    input        clk,
    input        mode,
    input        split_reset,
    input        start_stop,
    input        recall,
	 input        rst_n,
    input        stopwatch_runflag, // 秒表运行标志（1：运行，0：暂停）
    input [3:0]  saved_num,         // 分段记录数
    output reg [1:0] current_state  // 当前状态
);
parameter S0=2'b00;
parameter S1=2'b01;
parameter S2=2'b10;
parameter S3=2'b11;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        current_state <= S0; // 复位后默认进入S0（秒表）
    end else begin
        case (current_state)
            // ---------------- S0（秒表） ----------------
            S0: begin
                // 转移到S1（回看）：recall按下 + 秒表暂停 + 分段数≥1
                if (recall && !stopwatch_runflag && (saved_num >= 1)) begin
                    current_state <= S1;
                end
                // 转移到S2（时钟）：mode=1
                else if (mode) begin
                    current_state <= S2;
                end
                // 保持S0：其他情况
                else begin
                    current_state <= S0;
                end
            end

            // ---------------- S1（回看） ----------------
            S1: begin
                // 转移到S0：split_reset或start_stop按下
                if (split_reset || start_stop) begin
                    current_state <= S0;
                end
                // 转移到S2（时钟）：mode=1
                else if (mode) begin
                    current_state <= S2;
                end
                // 保持S1：其他情况
                else begin
                    current_state <= S1;
                end
            end

            // ---------------- S2（时钟） ----------------
            S2: begin
                // 转移到S3（日期）：mode=1
                if (mode) begin
                    current_state <= S3;
                end
                // 转移到S0（秒表）：mode=0
                else if (!mode) begin
                    current_state <= S2;
                end
            end

            // ---------------- S3（日期） ----------------
            S3: begin
                // 转移到S0（秒表）：mode=0
                if (mode) begin
                    current_state <= S0;
                end
                // 保持S3：其他情况
                else begin
                    current_state <= S3;
                end
            end

            // 默认：复位到S0
            default: current_state <= S0;
        endcase
    end
end
endmodule
