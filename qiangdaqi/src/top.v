`timescale 1ns/1ps
module top(

    input   wire            i_sys_clk       ,
    input   wire            i_sys_rstn      ,
    input   wire    [7:0]   i_key           ,


    output  wire    [7:0]   o_ledseg8x8_seg ,//数码管段选
    output  wire    [10:0]   o_ledseg8x8_cs  ,//数码管片选

    output  wire    [7:0]   o_disp_led      ,
    output  wire            o_beep           

);


wire            s_host_start      ;
wire            s_host_ji_shi     ;
wire    [3:0]   s_player          ;

wire            s_inc_score       ;
wire            s_dec_score       ;

wire [7:0]      s_key_filter_vaild;

assign  s_player[0]     =s_key_filter_vaild[0];
assign  s_player[1]     =s_key_filter_vaild[1];
assign  s_player[2]     =s_key_filter_vaild[2];
assign  s_player[3]     =s_key_filter_vaild[3];
assign  s_host_start    =s_key_filter_vaild[4];
assign  s_host_ji_shi   =s_key_filter_vaild[5];
assign  s_inc_score     =s_key_filter_vaild[6];
assign  s_dec_score     =s_key_filter_vaild[7];

genvar i;

generate 
    for(i=0;i<=7;i=i+1)begin:KEY_FILTE
        key_filter_inf #(
            .C_KEY_FILTER(32'd50_000_000/32'd50)  ,
            .C_KEY_DELAY (32'd50_000_000/32'd2 )
        )key_filter_inf_inst(
        
            .i_clk     (i_sys_clk),
            .i_rst     (1'b0),

            .i_key (i_key[i]),

            .o_key_vaild(s_key_filter_vaild[i]),
            .o_key_flag ()

        );

    end

endgenerate

wire [7:0]  s_disp_cnt_bcd0;
wire [3:0]  s_disp_palyer_bcd1;
wire        s_disp_bcd1_vaild;

fsm fsm_inst(

    .i_clk     (i_sys_clk),
    .i_rstn     (i_sys_rstn),

    .i_host  (s_host_start  ),
    .i_host_ji_shi(s_host_ji_shi),
    .i_player(s_player),

    .o_disp_bcd0(s_disp_cnt_bcd0),
    .o_disp_bcd1(s_disp_palyer_bcd1),
    .o_disp_bcd1_vaild(s_disp_bcd1_vaild),

    .o_disp_led(o_disp_led)      ,
    .o_beep    (o_beep    )         
);

wire [7:0]  s_1_cntxx_100;
wire [7:0]  s_2_cntxx_100;
wire [7:0]  s_3_cntxx_100;
wire [7:0]  s_4_cntxx_100;

cnt100 cnt100_inst1(

    .i_clk     (i_sys_clk),
    .i_clear_en(~i_sys_rstn),//清楚使能 1有效
    .i_en      (1'b1),//全局使能 1有效

    .i_cntxx_inc (s_inc_score&&s_disp_palyer_bcd1==4'd1),//增加标志
    .i_cntxx_dec (s_dec_score&&s_disp_palyer_bcd1==4'd1),//减少标志
    .i_cntxx_flag(1'b0),//增加标志

    .o_cntxx     (s_1_cntxx_100     ),//输出bcd码
    .o_cntxx_flag() //增加进位
);

cnt100 cnt100_inst2(

    .i_clk     (i_sys_clk),
    .i_clear_en(~i_sys_rstn),//清楚使能 1有效
    .i_en      (1'b1),//全局使能 1有效

    .i_cntxx_inc (s_inc_score&&s_disp_palyer_bcd1==4'd2),//增加标志
    .i_cntxx_dec (s_dec_score&&s_disp_palyer_bcd1==4'd2),//减少标志
    .i_cntxx_flag(1'b0),//增加标志

    .o_cntxx     (s_2_cntxx_100     ),//输出bcd码
    .o_cntxx_flag() //增加进位
);

cnt100 cnt100_inst3(

    .i_clk     (i_sys_clk),
    .i_clear_en(~i_sys_rstn),//清楚使能 1有效
    .i_en      (1'b1),//全局使能 1有效

    .i_cntxx_inc (s_inc_score&&s_disp_palyer_bcd1==4'd3),//增加标志
    .i_cntxx_dec (s_dec_score&&s_disp_palyer_bcd1==4'd3),//减少标志
    .i_cntxx_flag(1'b0),//增加标志

    .o_cntxx     (s_3_cntxx_100     ),//输出bcd码
    .o_cntxx_flag() //增加进位
);


cnt100 cnt100_inst4(

    .i_clk     (i_sys_clk),
    .i_clear_en(~i_sys_rstn),//清楚使能 1有效
    .i_en      (1'b1),//全局使能 1有效

    .i_cntxx_inc (s_disp_bcd1_vaild&&s_disp_palyer_bcd1==4'd4),//增加标志
    .i_cntxx_dec (s_dec_score&&s_disp_palyer_bcd1==4'd4),//减少标志
    .i_cntxx_flag(1'b0),//增加标志

    .o_cntxx     (s_4_cntxx_100     ),//输出bcd码
    .o_cntxx_flag() //增加进位
);


ledseg8x8_inf #(
    .C_FRAME(32'd50_000_000/(32'd100*4'd11))//刷新率
)ledseg8x8_inf_inst(

    .i_clk     (i_sys_clk),

    .i_bcd0(s_1_cntxx_100[3:0]),//显示bcd码字0
    .i_bcd1(s_1_cntxx_100[7:4]),//显示bcd码字1
    .i_bcd2(s_2_cntxx_100[3:0]),//显示bcd码字2
    .i_bcd3(s_2_cntxx_100[7:4]),//显示bcd码字3
    .i_bcd4(s_3_cntxx_100[3:0]),//显示bcd码字4
    .i_bcd5(s_3_cntxx_100[7:4]),//显示bcd码字5
    .i_bcd6(s_4_cntxx_100[3:0]),//显示bcd码字6
    .i_bcd7(s_4_cntxx_100[7:4]),//显示bcd码字7
    .i_bcd8(s_disp_cnt_bcd0[3:0]),
    .i_bcd9(s_disp_cnt_bcd0[7:4]),
    .i_bcda(s_disp_palyer_bcd1[3:0]),

    .o_ledseg8x8_seg (o_ledseg8x8_seg ),//数码管段选
    .o_ledseg8x8_cs  (o_ledseg8x8_cs  ) //数码管片选

);


endmodule
