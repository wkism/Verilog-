// ============================================================
// 模块名：clk_divider_clock
// 功能：将50MHz系统时钟分频为多路时钟
// 输出：1Hz(秒钟) / 100Hz(按键) / 1kHz(显示) / 10kHz(秒表)
// ============================================================
module clk_divider_clock (
    input  wire clk_50m,
    input  wire rst_n,
    output reg  clk_1hz,
    output reg  clk_100hz,
    output reg  clk_1khz,
    output reg  clk_10khz
);

    reg [25:0] cnt_1hz;
    reg [18:0] cnt_100hz;
    reg [15:0] cnt_1khz;
    reg [12:0] cnt_10khz;

    // 1Hz: 50MHz / 2 / 25,000,000
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_1hz  <= 26'd0;
            clk_1hz  <= 1'b0;
        end
        else if (cnt_1hz == 26'd24_999_999) begin
            cnt_1hz  <= 26'd0;
            clk_1hz  <= ~clk_1hz;
        end
        else
            cnt_1hz <= cnt_1hz + 1'b1;
    end

    // 100Hz: 50MHz / 2 / 250,000
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_100hz  <= 19'd0;
            clk_100hz  <= 1'b0;
        end
        else if (cnt_100hz == 19'd249_999) begin
            cnt_100hz  <= 19'd0;
            clk_100hz  <= ~clk_100hz;
        end
        else
            cnt_100hz <= cnt_100hz + 1'b1;
    end

    // 1kHz: 50MHz / 2 / 25,000
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_1khz  <= 16'd0;
            clk_1khz  <= 1'b0;
        end
        else if (cnt_1khz == 16'd24_999) begin
            cnt_1khz  <= 16'd0;
            clk_1khz  <= ~clk_1khz;
        end
        else
            cnt_1khz <= cnt_1khz + 1'b1;
    end

    // 10kHz: 50MHz / 2 / 2,500
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt_10khz  <= 13'd0;
            clk_10khz  <= 1'b0;
        end
        else if (cnt_10khz == 13'd2_499) begin
            cnt_10khz  <= 13'd0;
            clk_10khz  <= ~clk_10khz;
        end
        else
            cnt_10khz <= cnt_10khz + 1'b1;
    end

endmodule
