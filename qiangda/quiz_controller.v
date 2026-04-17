module quiz_controller(
    input wire clk,
    input wire rst_n,
    input wire start_pulse,
    input wire timer_pulse,
    input wire add_pulse,
    input wire sub_pulse,
    input wire [3:0] player_pulse,
    output reg [7:0] score1,
    output reg [7:0] score2,
    output reg [7:0] score3,
    output reg [7:0] score4,
    output reg [3:0] current_player,  // 0表示无人答题，1-4表示选手编号
    output reg [3:0] countdown,
    output reg timing_active,
    output reg buzzer
);

    // 状态定义
    localparam IDLE      = 3'd0;
    localparam WAITING   = 3'd1;  // 等待抢答
    localparam ANSWERED  = 3'd2;  // 有人抢答
    localparam TIMING    = 3'd3;  // 计时中
    
    reg [2:0] state;
    reg [3:0] answered_player;
    
    // 1秒计数器（50MHz时钟）
    reg [25:0] timer_cnt;
    parameter ONE_SECOND = 26'd50_000_000;
    
    // 蜂鸣器控制（响0.5秒）
    reg [25:0] buzzer_cnt;
    parameter BUZZER_TIME = 26'd25_000_000;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            score1 <= 8'd0;
            score2 <= 8'd0;
            score3 <= 8'd0;
            score4 <= 8'd0;
            current_player <= 4'd0;
            countdown <= 4'd0;
            timing_active <= 1'b0;
            buzzer <= 1'b0;
            buzzer_cnt <= 26'd0;
            timer_cnt <= 26'd0;
            answered_player <= 4'd0;
        end else begin
            // 蜂鸣器控制
            if (buzzer) begin
                if (buzzer_cnt < BUZZER_TIME) begin
                    buzzer_cnt <= buzzer_cnt + 1'b1;
                end else begin
                    buzzer <= 1'b0;
                    buzzer_cnt <= 26'd0;
                end
            end
            
            case (state)
                IDLE: begin
                    current_player <= 4'd0;
                    timing_active <= 1'b0;
                    countdown <= 4'd0;
                    timer_cnt <= 26'd0;
                    
                    if (start_pulse) begin
                        state <= WAITING;
                        answered_player <= 4'd0;
                    end
                end
                
                WAITING: begin
                    // 检测抢答
                    if (player_pulse[0]) begin
                        answered_player <= 4'd1;
                        current_player <= 4'd1;
                        state <= ANSWERED;
                        buzzer <= 1'b1;
                        buzzer_cnt <= 26'd0;
                    end else if (player_pulse[1]) begin
                        answered_player <= 4'd2;
                        current_player <= 4'd2;
                        state <= ANSWERED;
                        buzzer <= 1'b1;
                        buzzer_cnt <= 26'd0;
                    end else if (player_pulse[2]) begin
                        answered_player <= 4'd3;
                        current_player <= 4'd3;
                        state <= ANSWERED;
                        buzzer <= 1'b1;
                        buzzer_cnt <= 26'd0;
                    end else if (player_pulse[3]) begin
                        answered_player <= 4'd4;
                        current_player <= 4'd4;
                        state <= ANSWERED;
                        buzzer <= 1'b1;
                        buzzer_cnt <= 26'd0;
                    end else if (start_pulse) begin
                        // 可以重新开始
                        state <= WAITING;
                        answered_player <= 4'd0;
                    end
                end
                
                ANSWERED: begin
                    // 有人抢答后，等待按计时键
                    if (timer_pulse) begin
                        state <= TIMING;
                        countdown <= 4'd10;
                        timer_cnt <= 26'd0;
                        timing_active <= 1'b1;
                    end else if (start_pulse) begin
                        // 可以重新开始新一轮
                        state <= WAITING;
                        current_player <= 4'd0;
                        answered_player <= 4'd0;
                    end
                end
                
                TIMING: begin
                    // 倒计时
                    if (timer_cnt < ONE_SECOND - 1) begin
                        timer_cnt <= timer_cnt + 1'b1;
                    end else begin
                        timer_cnt <= 26'd0;
                        if (countdown > 4'd1) begin
                            countdown <= countdown - 1'b1;
                        end else begin
                            // 时间到，扣分
                            countdown <= 4'd0;
                            timing_active <= 1'b0;
                            case (answered_player)
                                4'd1: score1 <= (score1 > 8'd0) ? (score1 - 8'd1) : 8'd0;
                                4'd2: score2 <= (score2 > 8'd0) ? (score2 - 8'd1) : 8'd0;
                                4'd3: score3 <= (score3 > 8'd0) ? (score3 - 8'd1) : 8'd0;
                                4'd4: score4 <= (score4 > 8'd0) ? (score4 - 8'd1) : 8'd0;
                            endcase
                            state <= IDLE;
                        end
                    end
                    
                    // 加分
                    if (add_pulse) begin
                        case (answered_player)
                            4'd1: score1 <= score1 + 8'd2;
                            4'd2: score2 <= score2 + 8'd2;
                            4'd3: score3 <= score3 + 8'd2;
                            4'd4: score4 <= score4 + 8'd2;
                        endcase
                        timing_active <= 1'b0;
                        countdown <= 4'd0;
                        state <= IDLE;
                    end
                    
                    // 减分
                    if (sub_pulse) begin
                        case (answered_player)
                            4'd1: score1 <= (score1 > 8'd0) ? (score1 - 8'd1) : 8'd0;
                            4'd2: score2 <= (score2 > 8'd0) ? (score2 - 8'd1) : 8'd0;
                            4'd3: score3 <= (score3 > 8'd0) ? (score3 - 8'd1) : 8'd0;
                            4'd4: score4 <= (score4 > 8'd0) ? (score4 - 8'd1) : 8'd0;
                        endcase
                        timing_active <= 1'b0;
                        countdown <= 4'd0;
                        state <= IDLE;
                    end
                    
                    // 可以开始新一轮
                    if (start_pulse) begin
                        state <= WAITING;
                        current_player <= 4'd0;
                        answered_player <= 4'd0;
                        timing_active <= 1'b0;
                        countdown <= 4'd0;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule