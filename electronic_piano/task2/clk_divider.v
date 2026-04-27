module clk_divider (
    input        clk_50m,
    input        rst_n,
    output reg   clk_5khz,
    output reg   clk_1khz
);

    reg [15:0] cnt_5k;
    reg [15:0] cnt_1k;

    // 产生 5kHz：50MHz / 10000 = 5kHz，半周期计数 4999
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_5k   <= 16'd0;
            clk_5khz <= 1'b0;
        end
        else if (cnt_5k == 16'd4999) begin
            cnt_5k   <= 16'd0;
            clk_5khz <= ~clk_5khz;
        end
        else
            cnt_5k <= cnt_5k + 1'b1;
    end

    // 产生 1kHz：50MHz / 50000 = 1kHz，半周期计数 24999
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_1k   <= 16'd0;
            clk_1khz <= 1'b0;
        end
        else if (cnt_1k == 16'd24999) begin
            cnt_1k   <= 16'd0;
            clk_1khz <= ~clk_1khz;
        end
        else
            cnt_1k <= cnt_1k + 1'b1;
    end

endmodule
