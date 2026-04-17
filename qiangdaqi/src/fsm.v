`timescale 1ns/1ps

module fsm(

    input   wire    i_clk ,
    input   wire    i_rstn ,

    input   wire    i_host,
    input   wire    i_host_ji_shi,

    input   wire    [3:0]   i_player,

    output  reg     [7:0]   o_disp_bcd0=4'hf,
    output  reg     [3:0]   o_disp_bcd1=4'hf,
    output  reg             o_disp_bcd1_vaild=1'b0,

    output  reg     [7:0]   o_disp_led      ,
    output  reg             o_beep             


);

reg [1:0]   STATE=2'd0;
reg [1:0]   STATE_PRE;
localparam  [2:0]   ST_IDLE     =2'd0,
                    ST_TIME     =2'd1,
                    ST_PLAYER   =2'd2,
                    ST_FINISH   =2'd3;



reg [31:0]  s_cnt_1s ;
reg         s_1s_flag;


reg [31:0]  s_cnt_200ms ;
reg         s_200ms_flag;

wire [7:0]  s_cntxx_100 ;

always@(posedge i_clk)begin
    if(s_cnt_200ms>=32'd10_000_000-1'b1)begin
        s_200ms_flag<=1'b1;
        s_cnt_200ms<=32'd0;
    end
    else begin
        s_cnt_200ms<=s_cnt_200ms+1'b1;
        s_200ms_flag<=1'b0;
    end
end

always@(posedge i_clk)begin
    STATE_PRE<=STATE;
end

always@(posedge i_clk)begin
    if(STATE==ST_IDLE)begin
        o_disp_led<=8'hff;
    end
    else if(STATE==ST_TIME&&s_200ms_flag)begin
        o_disp_led<=~o_disp_led;
    end
    else if(STATE==ST_PLAYER&&STATE_PRE!=ST_PLAYER)begin
        o_disp_led<={1'b1,7'd0};
    end
    else if(STATE==ST_PLAYER&&s_200ms_flag)begin
        o_disp_led<={o_disp_led[5:0],o_disp_led[6]};
    end
end


reg [31:0]  s_cnt_2s ;
reg         s_2s_flag;

always@(posedge i_clk)begin
    if(STATE==ST_FINISH)begin
        s_2s_flag<=1'b1;
        s_cnt_2s<=32'd0;
    end
    else if(s_cnt_2s>=32'd100_000_000-1'b1)begin
        s_2s_flag<=1'b0;
        s_cnt_2s<=32'd100_000_000-1'b1;
    end
    else begin
        s_cnt_2s<=s_cnt_2s+1'b1;
        s_2s_flag<=1'b1;
    end
end

always@(posedge i_clk)begin
    if(STATE==ST_FINISH)begin
        o_beep<=1'b1;
    end
    else if(~s_2s_flag)begin
        o_beep<=1'b0;
    end
end




always@(posedge i_clk)begin
    if(STATE!=ST_TIME)begin
        s_1s_flag<=1'b0;
        s_cnt_1s<=32'd0;
    end
    else if(s_cnt_1s>=32'd50_000_000-1'b1)begin
        s_1s_flag<=1'b1;
        s_cnt_1s<=32'd0;
    end
    else begin
        s_cnt_1s<=s_cnt_1s+1'b1;
        s_1s_flag<=1'b0;
    end
end

always@(posedge i_clk)begin
    if(~i_rstn)begin
        o_disp_bcd1_vaild<=1'b0;
        o_disp_bcd0<=8'hff;
        o_disp_bcd1<=4'hf;
    end 
    else begin
    case(STATE)
        ST_IDLE:begin

            o_disp_bcd1_vaild<=1'b0;
            o_disp_bcd0<=s_cntxx_100;
            if(i_host)begin
                STATE<=ST_TIME;
            end
        end
        ST_TIME:begin

            o_disp_bcd1_vaild<=1'b0;
            o_disp_bcd1<=4'hf;
            o_disp_bcd0<=s_cntxx_100;
            if(o_disp_bcd0==8'd0)begin
                STATE<=ST_PLAYER;
            end
        end
        ST_PLAYER:begin

            o_disp_bcd0<=8'hff;
            if(i_player!=4'd0)begin
                STATE<=ST_FINISH;
                o_disp_bcd1_vaild<=1'b1;
                if(i_player[0])begin
                    o_disp_bcd1<=4'h1;
                end
                else if(i_player[1])begin
                    o_disp_bcd1<=4'h2;
                end
                else if(i_player[2])begin
                    o_disp_bcd1<=4'h3;
                end
                else if(i_player[3])begin
                    o_disp_bcd1<=4'h4;
                end
            end
        end
        ST_FINISH:begin

            o_disp_bcd1_vaild<=1'b0;
            o_disp_bcd0<=8'hff;
            STATE<=ST_IDLE;
        end
        default:STATE<=ST_IDLE;
    endcase
    end
end



cnt100 cnt100_inst1(

    .i_clk     (i_clk  ),
    .i_clear_en(STATE==ST_IDLE),//清楚使能 1有效
    .i_en      (1'b1),//全局使能 1有效

    .i_cntxx_inc (STATE==ST_IDLE&&i_host_ji_shi),//增加标志
    .i_cntxx_dec (STATE==ST_TIME&&s_1s_flag),//减少标志
    .i_cntxx_flag(1'b0),//增加标志

    .o_cntxx     (s_cntxx_100),//输出bcd码
    .o_cntxx_flag(           ) //增加进位
);



endmodule

