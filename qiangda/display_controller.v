module display_controller(
    input wire clk,
    input wire rst_n,
    input wire [7:0] score1,
    input wire [7:0] score2,
    input wire [7:0] score3,
    input wire [7:0] score4,
    input wire [3:0] current_player,
    input wire [3:0] countdown,
    input wire timing_active,
    output reg [7:0] seg,
    output reg [10:0] dig
);

    // 扫描分频器（约1kHz扫描频率）
    reg [15:0] scan_cnt;
    reg [3:0] scan_index;
    
    parameter SCAN_FREQ = 16'd50_000; // 50MHz/50000 = 1kHz
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_cnt <= 16'd0;
            scan_index <= 4'd0;
        end else begin
            if (scan_cnt < SCAN_FREQ - 1) begin
                scan_cnt <= scan_cnt + 1'b1;
            end else begin
                scan_cnt <= 16'd0;
                if (scan_index < 4'd10) begin
                    scan_index <= scan_index + 1'b1;
                end else begin
                    scan_index <= 4'd0;
                end
            end
        end
    end
    
    // BCD转换
    wire [3:0] score1_tens = score1 / 10;
    wire [3:0] score1_ones = score1 % 10;
    wire [3:0] score2_tens = score2 / 10;
    wire [3:0] score2_ones = score2 % 10;
    wire [3:0] score3_tens = score3 / 10;
    wire [3:0] score3_ones = score3 % 10;
    wire [3:0] score4_tens = score4 / 10;
    wire [3:0] score4_ones = score4 % 10;
    
    wire [3:0] countdown_tens = countdown / 10;
    wire [3:0] countdown_ones = countdown % 10;
    
    reg [3:0] current_digit;
    
    // 位选控制（低有效）
    always @(*) begin
        dig = 11'b11111111111;
        dig[scan_index] = 1'b0;
    end
    
    // 选择当前显示的数字
    always @(*) begin
        case (scan_index)
            4'd0:  current_digit = score1_tens;
            4'd1:  current_digit = score1_ones;
            4'd2:  current_digit = score2_tens;
            4'd3:  current_digit = score2_ones;
            4'd4:  current_digit = score3_tens;
            4'd5:  current_digit = score3_ones;
            4'd6:  current_digit = score4_tens;
            4'd7:  current_digit = score4_ones;
            4'd8:  begin
                if (timing_active)
                    current_digit = countdown_tens;
                else
                    current_digit = 4'd10; // 显示横杠
            end
            4'd9:  begin
                if (timing_active)
                    current_digit = countdown_ones;
                else
                    current_digit = 4'd10; // 显示横杠
            end
            4'd10: begin
                if (timing_active && current_player != 4'd0)
                    current_digit = current_player;
                else
                    current_digit = 4'd10; // 显示横杠
            end
            default: current_digit = 4'd10;
        endcase
    end
    
    // 7段译码器（共阳，高有效）
    // seg = {dp, g, f, e, d, c, b, a}
    always @(*) begin
        case (current_digit)
            4'd0: seg = 8'b00111111; // 0
            4'd1: seg = 8'b00000110; // 1
            4'd2: seg = 8'b01011011; // 2
            4'd3: seg = 8'b01001111; // 3
            4'd4: seg = 8'b01100110; // 4
            4'd5: seg = 8'b01101101; // 5
            4'd6: seg = 8'b01111101; // 6
            4'd7: seg = 8'b00000111; // 7
            4'd8: seg = 8'b01111111; // 8
            4'd9: seg = 8'b01101111; // 9
            4'd10: seg = 8'b01000000; // 横杠 (-)
            default: seg = 8'b00000000; // 熄灭
        endcase
    end

endmodule