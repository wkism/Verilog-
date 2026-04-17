`timescale 1ns/1ps
module key_filter_inf#(
    parameter   [31:0]  C_KEY_FILTER=32'd50_000_000/32'd50  ,//按键消抖时间
    parameter   [31:0]  C_KEY_DELAY =32'd50_000_000/32'd2    //长按产生间隔
)(

    input   wire    i_clk ,//系统时钟
    input   wire    i_rst ,//全局复位

    input   wire    i_key ,//输入按键

    output  reg     o_key_vaild,//输出脉冲
    output  reg     o_key_flag  //当长按多次输出脉冲

);

reg [1:0]   STATE;
localparam  [1:0]   ST_IDLE         =2'b00,       
                    ST_FILTER       =2'b01,       
                    ST_FILTER_VAILD =2'b11,
                    ST_FILTER_DELAY =2'b10;

reg         s_cnt_filter_en;
reg [31:0]  s_cnt_filter;
reg         s_cnt_filter_vaild;

reg         s_cnt_filter_delay_en;
reg [31:0]  s_cnt_filter_delay;
reg         s_cnt_filter_delay_vaild;
reg         s_reg_cnt_filter_delay_vaild;

always@(posedge i_clk)begin
    if(~s_cnt_filter_en)begin
        s_cnt_filter<=32'd0;
        s_cnt_filter_vaild<=1'b0;
    end 
    else if(s_cnt_filter>=C_KEY_FILTER)begin
        s_cnt_filter<=C_KEY_FILTER;
        s_cnt_filter_vaild<=1'b1;
    end
    else begin
        s_cnt_filter<=s_cnt_filter+1'b1;
        s_cnt_filter_vaild<=1'b0;
    end
end

always@(posedge i_clk)begin
    if(~s_cnt_filter_delay_en)begin
        s_cnt_filter_delay<=32'd0;
        s_cnt_filter_delay_vaild<=1'b0;
    end 
    else if(s_cnt_filter_delay>=C_KEY_DELAY)begin
        s_cnt_filter_delay<=C_KEY_DELAY;
        s_cnt_filter_delay_vaild<=1'b1;
    end
    else begin
        s_cnt_filter_delay<=s_cnt_filter_delay+1'b1;
        s_cnt_filter_delay_vaild<=1'b0;
    end
end

always@(posedge i_clk)begin
    s_reg_cnt_filter_delay_vaild<=s_cnt_filter_delay_vaild;
end

always@(posedge i_clk)begin
    if(i_rst)begin
        s_cnt_filter_en<=1'b0;
        s_cnt_filter_delay_en<=1'b0;
        o_key_vaild<=1'b0;
        o_key_flag <=1'b0;
    end
    else begin
        case(STATE)
            ST_IDLE:begin

                s_cnt_filter_en<=1'b0;
                s_cnt_filter_delay_en<=1'b0;
                o_key_vaild<=1'b0;
                o_key_flag <=1'b0;
                if(~i_key)begin
                    STATE<=ST_FILTER;
                end
            end
            ST_FILTER:begin

                s_cnt_filter_en<=1'b1;
                s_cnt_filter_delay_en<=1'b0;
                o_key_vaild<=1'b0;
                o_key_flag <=1'b0;
                if(i_key)begin
                    STATE<=ST_IDLE;
                end
                else if(s_cnt_filter_vaild)begin
                    STATE<=ST_FILTER_VAILD;
                end
            end
            ST_FILTER_VAILD:begin

                s_cnt_filter_en<=1'b0;
                s_cnt_filter_delay_en<=1'b0;
                o_key_vaild<=1'b1;
                o_key_flag<=1'b1;
                STATE<=ST_FILTER_DELAY;
            end
            ST_FILTER_DELAY:begin

                o_key_vaild<=1'b0;
                s_cnt_filter_en<=1'b0;
                if(i_key)begin
                    STATE<=ST_IDLE;
                    o_key_flag<=1'b0;
                    s_cnt_filter_delay_en<=1'b0; 
                end
                else if(s_cnt_filter_delay_vaild&&
                        ~s_reg_cnt_filter_delay_vaild)begin
                    o_key_flag<=1'b1;
                    s_cnt_filter_delay_en<=1'b0; 
                end
                else begin
                    o_key_flag<=1'b0;
                    s_cnt_filter_delay_en<=1'b1; 
                end
            end
            default:STATE<=ST_IDLE;
        endcase

    end
end





endmodule

