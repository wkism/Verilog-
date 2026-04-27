// ============================================================
// 模块名：stopwatch（修正版）
// 修改：sw_min BCD 进位增加 8'h99 上溢回绕检查
// ============================================================
module stopwatch (
    input  wire       clk_10khz,
    input  wire       rst_n,
    input  wire       sw_start,
    input  wire       sw_stop,
    input  wire       sw_reset,
    output reg  [7:0] sw_min,
    output reg  [7:0] sw_sec,
    output reg  [7:0] sw_cs,
    output reg        sw_running
);

    reg [6:0] cs_cnt;

    always @(posedge clk_10khz or negedge rst_n) begin
        if (!rst_n)
            sw_running <= 1'b0;
        else begin
            if (sw_start) sw_running <= 1'b1;
            if (sw_stop)  sw_running <= 1'b0;
            if (sw_reset) sw_running <= 1'b0;
        end
    end

    always @(posedge clk_10khz or negedge rst_n) begin
        if (!rst_n) begin
            sw_min <= 8'h00; sw_sec <= 8'h00;
            sw_cs  <= 8'h00; cs_cnt <= 7'd0;
        end else if (sw_reset) begin
            sw_min <= 8'h00; sw_sec <= 8'h00;
            sw_cs  <= 8'h00; cs_cnt <= 7'd0;
        end else if (sw_running) begin
            if (cs_cnt == 7'd99) begin
                cs_cnt <= 7'd0;
                // 百分秒 BCD +1
                if (sw_cs == 8'h99) begin
                    sw_cs <= 8'h00;
                    // 秒 BCD +1
                    if (sw_sec == 8'h59) begin
                        sw_sec <= 8'h00;
                        // 修正：先判断 99 分上溢
                        if (sw_min == 8'h99)
                            sw_min <= 8'h00;          // 回绕
                        else if (sw_min[3:0] == 4'h9)
                            sw_min <= {sw_min[7:4]+4'h1, 4'h0};
                        else
                            sw_min <= sw_min + 8'h01;
                    end else if (sw_sec[3:0] == 4'h9)
                        sw_sec <= {sw_sec[7:4]+4'h1, 4'h0};
                    else
                        sw_sec <= sw_sec + 8'h01;
                end else if (sw_cs[3:0] == 4'h9)
                    sw_cs <= {sw_cs[7:4]+4'h1, 4'h0};
                else
                    sw_cs <= sw_cs + 8'h01;
            end else
                cs_cnt <= cs_cnt + 1'b1;
        end
    end

endmodule

