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

    // BCD 加1函数
    function [7:0] bcd_hour_inc;
        input [7:0] h_in;
        begin
            if      (h_in == 8'h23)       bcd_hour_inc = 8'h00;
            else if (h_in[3:0] == 4'h9)   bcd_hour_inc = {h_in[7:4]+4'h1, 4'h0};
            else                           bcd_hour_inc = h_in + 8'h01;
        end
    endfunction

    function [7:0] bcd_minsec_inc;
        input [7:0] ms_in;
        begin
            if      (ms_in == 8'h59)       bcd_minsec_inc = 8'h00;
            else if (ms_in[3:0] == 4'h9)   bcd_minsec_inc = {ms_in[7:4]+4'h1, 4'h0};
            else                            bcd_minsec_inc = ms_in + 8'h01;
        end
    endfunction

    reg counting_en;
    reg clk_1hz_reg;
    reg [23:0] clk_div_cnt;
    
    // 生成1Hz脉冲（从50MHz分频）
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_div_cnt <= 24'd0;
            clk_1hz_reg <= 1'b0;
        end
        else if (clk_div_cnt == 24'd24_999_999) begin  // 50MHz/2 = 25M，得到1Hz脉冲
            clk_div_cnt <= 24'd0;
            clk_1hz_reg <= 1'b1;  // 产生一个时钟周期的脉冲
        end
        else begin
            clk_div_cnt <= clk_div_cnt + 1'b1;
            clk_1hz_reg <= 1'b0;
        end
    end

    // 状态机：控制计时的使能
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counting_en <= 1'b1;
        end
        else begin
            if (confirm)
                counting_en <= 1'b1;
            else if (set_time_en)
                counting_en <= 1'b0;
        end
    end

    // 统一使用快时钟（50MHz）处理所有逻辑
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hour <= 8'h00;
            min  <= 8'h00;
            sec  <= 8'h00;
        end
        else begin
            // 调时模式
            if (set_time_en) begin
                if (set_hour_add)
                    hour <= bcd_hour_inc(hour);
                if (set_min_add)
                    min  <= bcd_minsec_inc(min);
            end
            // 正常走时模式（使用1Hz脉冲）
            else if (counting_en && clk_1hz_reg) begin
                if (sec == 8'h59) begin
                    sec <= 8'h00;
                    if (min == 8'h59) begin
                        min  <= 8'h00;
                        hour <= bcd_hour_inc(hour);
                    end else
                        min  <= bcd_minsec_inc(min);
                end else
                    sec <= bcd_minsec_inc(sec);
            end
        end
    end

endmodule