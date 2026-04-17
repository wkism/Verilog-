module elevator (
    input                     sys_clk,
    input                     sys_rst_n,
    input                     chaozhong,
    input                     quick_close,//快速关门
    input                     quick_open,//快速开门
    input         [9:0]       key,                  //梯内梯外的十个按键 1234 123u 234d
    output        [6:0]       seg_ledn ,    // 数码管段选
    output        [2:0]       led_uprequest_flagn,//0表示1楼  123楼上升的灯标志输出
    output        [3:1]       led_downrequest_flagn,//0表示1楼  234楼下降的灯标志输出
    output        [3:0]       led_inrequest_flagn,//0表示1楼  1234楼的内部请求
    output        [5:0]       led_door_flagn,      //开门状态灯指示
    output                    led_state_upn,       //电梯上升状态灯指示
    output                    led_state_downn,       //电梯下降状态灯指示
	output                    beep_outn,            //蜂鸣器输出
	output                    led_open_flagn          
);

wire [7:0] seg_led              ;
wire [2:0] led_uprequest_flag   ;
wire [3:1] led_downrequest_flag ;
wire [3:0] led_inrequest_flag   ;
wire [5:0] led_door_flag        ;
wire       led_state_up         ;
wire       led_state_down       ;
wire       beep_out             ;
wire       led_open_flag        ; 
wire [4:0] keyvalue;
wire       keyfinish;
wire [2:0] num;       //电梯所在层数
wire       LIFT_RST_N;
wire [9:0] key_in;

assign seg_ledn              = ~seg_led              ;
assign led_uprequest_flagn   = ~led_uprequest_flag   ;
assign led_downrequest_flagn = ~led_downrequest_flag ;
assign led_inrequest_flagn   = ~led_inrequest_flag   ;
assign led_door_flagn        = ~led_door_flag        ;
assign led_state_upn         = ~led_state_up         ;
assign led_state_downn       = ~led_state_down       ;
assign beep_outn             = ~beep_out             ; 
assign led_open_flagn        = ~led_open_flag        ;

//parameter define
//*****************************************************
//**                    main code
//*****************************************************
/* scankeyboard_debounce u_scankeyboard_debounce(
    .CLK_50M(sys_clk),
    .RST_N(sys_rst_n),
    .r(r),
    .c(c),
    .keyvalue(keyvalue),
    .keyfinish(keyfinish)
); */
key_debounce u_key_debounce_0(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[0]), //外部输入的按键值
.key_filter (key_in[0])//按键消抖后的值
);

key_debounce u_key_debounce_1(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[1]), //外部输入的按键值
.key_filter (key_in[1])//按键消抖后的值
);

key_debounce u_key_debounce_2(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[2]), //外部输入的按键值
.key_filter (key_in[2])//按键消抖后的值
);

key_debounce u_key_debounce_3(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[3]), //外部输入的按键值
.key_filter (key_in[3])//按键消抖后的值
);

key_debounce u_key_debounce_4(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[4]), //外部输入的按键值
.key_filter (key_in[4])//按键消抖后的值
);

key_debounce u_key_debounce_5(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[5]), //外部输入的按键值
.key_filter (key_in[5])//按键消抖后的值
);

key_debounce u_key_debounce_6(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[6]), //外部输入的按键值
.key_filter (key_in[6])//按键消抖后的值
);

key_debounce u_key_debounce_7(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[7]), //外部输入的按键值
.key_filter (key_in[7])//按键消抖后的值
);

key_debounce u_key_debounce_8(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[8]), //外部输入的按键值
.key_filter (key_in[8])//按键消抖后的值
);

key_debounce u_key_debounce_9(
.sys_clk    (sys_clk),
.sys_rst_n  (sys_rst_n),
.key        (key[9]), //外部输入的按键值
.key_filter (key_in[9])//按键消抖后的值
);


key_scanner u_key_scanner(
    .CLK_50M(sys_clk),
    .RST_N(sys_rst_n),
    .key_in(key_in),        // 10个按键输入
    .keyvalue(keyvalue),
    .keyfinish(keyfinish)
);

elevator_control u_elevator_control(

     .CLK_50M(sys_clk),
     .RST_N(LIFT_RST_N),
     .keyfinish(keyfinish),
     .keyvalue(keyvalue), //矩阵键盘键值
     .led_uprequest_flag(led_uprequest_flag),//0表示1楼  123楼上升的灯标志输出
     .led_downrequest_flag(led_downrequest_flag),//0表示1楼  234楼下降的灯标志输出
     .led_inrequest_flag(led_inrequest_flag),//0表示1楼  1234楼的内部请求
     .led_door_flag(led_door_flag),      //开门状态灯指示
     .led_state_up(led_state_up),      //电梯上升状态灯指示
     .led_state_down(led_state_down),       //电梯下降状态灯指示
     .num(num),       //电梯所在层数
	  .beep_out(beep_out),    //蜂鸣器输出  超重
	  .led_open_flag(led_open_flag),
	  .chaozhong(chaozhong),
	  .quick_open(quick_open),
	  .quick_close(quick_close)
);
system_ctrl u_system_ctrl(
	 .CLK_50M(sys_clk),
	 .RST_N(sys_rst_n), 
	 .LIFT_RST_N(LIFT_RST_N)
);
//每当脉冲信号到达时，使数码管显示的数值加1
seg_led_static u_seg_led_static (
    .clk        (sys_clk  ), 
    .rst_n      (sys_rst_n),
    .sel        (),
    .seg_led    (seg_led  ),
    .num        (num)
);
endmodule 