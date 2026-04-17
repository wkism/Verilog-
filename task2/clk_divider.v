module clk_divider (
    input  clk_50m,
    input  rst_n,
    output reg clk_5khz,    // 键盘扫描时钟
    output reg clk_1khz     // 去抖动时钟
);

    reg [15:0] cnt_5k;      // 50MHz÷5kHz = 10000
    reg [15:0] cnt_1k;      // 50MHz÷1kHz = 50000

    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_5k <= 16'd0;
            clk_5khz <= 1'b0;
        end
        else if (cnt_5k == 16'd4999) begin  // 分频因子：10000/2 - 1
            cnt_5k <= 16'd0;
            clk_5khz <= ~clk_5khz;
        end
        else
            cnt_5k <= cnt_5k + 1'b1;
    end

    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_1k <= 16'd0;
            clk_1khz <= 1'b0;
        end
        else if (cnt_1k == 16'd24999) begin  // 分频因子：50000/2 - 1
            cnt_1k <= 16'd0;
            clk_1khz <= ~clk_1khz;
        end
        else
            cnt_1k <= cnt_1k + 1'b1;
    end

endmodule
