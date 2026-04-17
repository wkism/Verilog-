`resetall
`default_nettype none
`timescale 1ns/1ps
module cnt100#(
    parameter   [7:0]   C_CNT_INIT_VALUE={4'd0,4'd0},//初始化值
    parameter   [7:0]   C_CNT_MAX_VALUE ={4'd9,4'd9},//计数最大值
    parameter   [7:0]   C_CNT_MIN_VALUE ={4'd0,4'd0} //计数最小值
)(

    input   wire    i_clk       ,//全局时钟
    input   wire    i_clear_en  ,//清楚使能 1有效
    input   wire    i_en        ,//全局使能 1有效

    input   wire    i_cntxx_inc ,//增加标志
    input   wire    i_cntxx_dec ,//减少标志
    input   wire    i_cntxx_flag,//增加标志

    output  reg     [7:0]   o_cntxx         ,//输出bcd码
    output  reg             o_cntxx_flag     //增加进位
);

reg [7:0]   s_cntxx     ;
reg         s_cntxx_flag;

always @(posedge i_clk) begin
    o_cntxx     <=s_cntxx     ;
    o_cntxx_flag<=s_cntxx_flag;
end


always@(posedge i_clk)begin
    if(i_clear_en)begin
        s_cntxx<=C_CNT_INIT_VALUE;
    end
    else if(i_cntxx_inc)begin
        if(s_cntxx[7:4]>=C_CNT_MAX_VALUE[7:4]&&s_cntxx[3:0]>=C_CNT_MAX_VALUE[3:0])begin
            s_cntxx[7:4]<=C_CNT_MIN_VALUE[7:4];
            s_cntxx[3:0]<=C_CNT_MIN_VALUE[3:0];
        end
        else if(s_cntxx[3:0]>=4'd9)begin
            s_cntxx[7:4]<=s_cntxx[7:4]+1'b1;
            s_cntxx[3:0]<=4'd0;
        end
        else begin
            s_cntxx[7:4]<=s_cntxx[7:4];
            s_cntxx[3:0]<=s_cntxx[3:0]+1'b1;
        end
    end
    else if(i_cntxx_dec)begin
        if(s_cntxx[7:4]<=C_CNT_MIN_VALUE[7:4]&&s_cntxx[3:0]<=C_CNT_MIN_VALUE[3:0])begin
            s_cntxx[7:4]<=C_CNT_MAX_VALUE[7:4];
            s_cntxx[3:0]<=C_CNT_MAX_VALUE[3:0];
        end
        else if(s_cntxx[3:0]==4'd0)begin
            s_cntxx[7:4]<=s_cntxx[7:4]-1'b1;
            s_cntxx[3:0]<=4'd9;
        end
        else begin
            s_cntxx[7:4]<=s_cntxx[7:4];
            s_cntxx[3:0]<=s_cntxx[3:0]-1'b1;
        end
    end
    else if(~i_en)begin
        s_cntxx<=s_cntxx;
    end
    else if(i_cntxx_flag)begin
        if(s_cntxx[7:4]>=C_CNT_MAX_VALUE[7:4]&&s_cntxx[3:0]>=C_CNT_MAX_VALUE[3:0])begin
            s_cntxx[7:4]<=C_CNT_MIN_VALUE[7:4];
            s_cntxx[3:0]<=C_CNT_MIN_VALUE[3:0];
        end
        else if(s_cntxx[3:0]>=4'd9)begin
            s_cntxx[7:4]<=s_cntxx[7:4]+1'b1;
            s_cntxx[3:0]<=4'd0;
        end
        else begin
            s_cntxx[7:4]<=s_cntxx[7:4];
            s_cntxx[3:0]<=s_cntxx[3:0]+1'b1;
        end
    end
end



always@(posedge i_clk)begin
    if(i_clear_en)begin
        s_cntxx_flag<=1'b0;
    end
    else if(~i_en)begin
        s_cntxx_flag<=1'b0;
    end
    else if(s_cntxx[7:4]>=C_CNT_MAX_VALUE[7:4]&&s_cntxx[3:0]>=C_CNT_MAX_VALUE[3:0]&&i_cntxx_flag)begin
        s_cntxx_flag<=1'b1;
    end 
    else begin
        s_cntxx_flag<=1'b0;
    end
end


endmodule

`resetall
