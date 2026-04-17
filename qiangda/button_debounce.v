module button_debounce(
    input wire clk,           // 50MHz时钟
    input wire rst_n,
    input wire btn_in,
    output reg btn_pulse      // 单脉冲输出
);

    parameter DEBOUNCE_TIME = 20'd1_000_000; // 20ms去抖时间（50MHz时钟）
    
    reg [19:0] cnt;
    reg btn_sync1, btn_sync2;
    reg btn_stable;
    reg btn_stable_d;
    
    // 双触发器同步
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            btn_sync1 <= 1'b0;
            btn_sync2 <= 1'b0;
        end else begin
            btn_sync1 <= btn_in;
            btn_sync2 <= btn_sync1;
        end
    end
    
    // 去抖计数器
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 20'd0;
            btn_stable <= 1'b0;
        end else begin
            if (btn_sync2 == btn_stable) begin
                cnt <= 20'd0;
            end else begin
                if (cnt < DEBOUNCE_TIME) begin
                    cnt <= cnt + 1'b1;
                end else begin
                    btn_stable <= btn_sync2;
                    cnt <= 20'd0;
                end
            end
        end
    end
    
    // 上升沿检测，生成单脉冲
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            btn_stable_d <= 1'b0;
            btn_pulse <= 1'b0;
        end else begin
            btn_stable_d <= btn_stable;
            btn_pulse <= btn_stable & ~btn_stable_d;
        end
    end

endmodule