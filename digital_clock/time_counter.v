// ============================================================
// 模块名：time_counter
// 功能：BCD格式时/分/秒计数，支持校时设置
// 格式：hour/min/sec 均为BCD码
//       高4位=十位，低4位=个位
module time_counter (
    input  wire       clk_1hz,
    input  wire       clk,
    input  wire       rst_n,
    input  wire       set_time_en,
    input  wire       set_hour_add,
    input  wire       set_min_add,
    input  wire       confirm,
    output reg  [7:0] hour,
    output reg  [7:0] min,
    output reg  [7:0] sec
);

    // BCD加1函数
    function [7:0] bcd_hour_inc;
        input [7:0] h_in;
        begin
            if (h_in == 8'h23)
                bcd_hour_inc = 8'h00;
            else if (h_in[3:0] == 4'h9)
                bcd_hour_inc = {h_in[7:4] + 4'h1, 4'h0};
            else
                bcd_hour_inc = h_in + 8'h01;
        end
    endfunction

    function [7:0] bcd_minsec_inc;
        input [7:0] ms_in;
        begin
            if (ms_in == 8'h59)
                bcd_minsec_inc = 8'h00;
            else if (ms_in[3:0] == 4'h9)
                bcd_minsec_inc = {ms_in[7:4] + 4'h1, 4'h0};
            else
                bcd_minsec_inc = ms_in + 8'h01;
        end
    endfunction

    reg counting_en;
    reg [7:0] hour_next, min_next, sec_next;
    reg counting_en_next;

    // 组合逻辑：计算下一状态
    always @(*) begin
        hour_next = hour;
        min_next = min;
        sec_next = sec;
        counting_en_next = counting_en;
        
        if (!rst_n) begin
            hour_next = 8'h00;
            min_next = 8'h00;
            sec_next = 8'h00;
            counting_en_next = 1'b1;
        end
        else if (set_time_en) begin
            counting_en_next = 1'b0;
            if (set_hour_add)
                hour_next = bcd_hour_inc(hour);
            if (set_min_add)
                min_next = bcd_minsec_inc(min);
        end
        else if (confirm) begin
            counting_en_next = 1'b1;
        end
        else if (!set_time_en && counting_en) begin
            // 正常走时
            if (sec == 8'h59) begin
                sec_next = 8'h00;
                if (min == 8'h59) begin
                    min_next = 8'h00;
                    hour_next = bcd_hour_inc(hour);
                end
                else
                    min_next = bcd_minsec_inc(min);
            end
            else
                sec_next = bcd_minsec_inc(sec);
        end
    end

    // 时序逻辑：更新状态
    always @(posedge clk_1hz or negedge rst_n) begin
        if (!rst_n) begin
            hour <= 8'h00;
            min <= 8'h00;
            sec <= 8'h00;
            counting_en <= 1'b1;
        end
        else begin
            hour <= hour_next;
            min <= min_next;
            sec <= sec_next;
            counting_en <= counting_en_next;
        end
    end

endmodule