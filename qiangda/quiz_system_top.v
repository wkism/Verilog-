module quiz_system_top(
    input wire clk,              // 50MHz系统时钟
    input wire rst_n,            // 复位按键（低有效）
    input wire start_btn,        // 开始抢答按键
    input wire timer_btn,        // 计时按键
    input wire add_btn,          // 加分按键
    input wire sub_btn,          // 减分按键
    input wire [3:0] player_btn, // 四个选手按键
    output wire buzzer,          // 蜂鸣器
    output wire [7:0] seg,       // 数码管段选（共阳，高有效）
    output wire [10:0] dig       // 数码管位选（低有效）
);

    // 去抖后的信号
    wire start_pulse, timer_pulse, add_pulse, sub_pulse;
    wire [3:0] player_pulse;
    
    // 控制器输出信号
    wire [7:0] score1, score2, score3, score4;
    wire [3:0] current_player;
    wire [3:0] countdown;
    wire timing_active;
    
    // 输入去抖模块实例化
    button_debounce u_start_db(
        .clk(clk),
        .rst_n(rst_n),
        .btn_in(start_btn),
        .btn_pulse(start_pulse)
    );
    
    button_debounce u_timer_db(
        .clk(clk),
        .rst_n(rst_n),
        .btn_in(timer_btn),
        .btn_pulse(timer_pulse)
    );
    
    button_debounce u_add_db(
        .clk(clk),
        .rst_n(rst_n),
        .btn_in(add_btn),
        .btn_pulse(add_pulse)
    );
    
    button_debounce u_sub_db(
        .clk(clk),
        .rst_n(rst_n),
        .btn_in(sub_btn),
        .btn_pulse(sub_pulse)
    );
    
    genvar i;
    generate
        for(i = 0; i < 4; i = i + 1) begin: player_db
            button_debounce u_player_db(
                .clk(clk),
                .rst_n(rst_n),
                .btn_in(player_btn[i]),
                .btn_pulse(player_pulse[i])
            );
        end
    endgenerate
    
    // 控制器模块
    quiz_controller u_controller(
        .clk(clk),
        .rst_n(rst_n),
        .start_pulse(start_pulse),
        .timer_pulse(timer_pulse),
        .add_pulse(add_pulse),
        .sub_pulse(sub_pulse),
        .player_pulse(player_pulse),
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .score4(score4),
        .current_player(current_player),
        .countdown(countdown),
        .timing_active(timing_active),
        .buzzer(buzzer)
    );
    
    // 数码管显示模块
    display_controller u_display(
        .clk(clk),
        .rst_n(rst_n),
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .score4(score4),
        .current_player(current_player),
        .countdown(countdown),
        .timing_active(timing_active),
        .seg(seg),
        .dig(dig)
    );

endmodule