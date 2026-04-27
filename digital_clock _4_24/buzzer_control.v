// ============================================================
// 模块名：buzzer_control
// 功能：闹钟蜂鸣器驱动，产生1kHz方波
// ============================================================
module buzzer_control (
    input  wire clk,
    input  wire rst_n,
    input  wire alarm_on,
    output reg  buzzer
);

    reg [15:0] buzzer_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            buzzer_cnt <= 16'd0;
            buzzer     <= 1'b0;
        end
        else if (alarm_on) begin
            // 产生1kHz方波（50MHz÷25000 = 2kHz，÷2 = 1kHz）
            if (buzzer_cnt == 16'd24_999) begin
                buzzer_cnt <= 16'd0;
                buzzer     <= ~buzzer;
            end
            else
                buzzer_cnt <= buzzer_cnt + 1'b1;
        end
        else begin
            buzzer_cnt <= 16'd0;
            buzzer     <= 1'b0;
        end
    end

endmodule
