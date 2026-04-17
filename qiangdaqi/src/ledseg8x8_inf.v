`resetall
`default_nettype none
`timescale 1ns/1ps

module ledseg8x8_inf#(
    parameter   [31:0]  C_FRAME=32'd50_000_000/(32'd100*4'd8)//刷新率
)(

    input   wire    i_clk ,//全局时钟

    input   wire    [7:0]   i_bcd0,//显示bcd码字0
    input   wire    [7:0]   i_bcd1,//显示bcd码字1
    input   wire    [7:0]   i_bcd2,//显示bcd码字2
    input   wire    [7:0]   i_bcd3,//显示bcd码字3
    input   wire    [7:0]   i_bcd4,//显示bcd码字4
    input   wire    [7:0]   i_bcd5,//显示bcd码字5
    input   wire    [7:0]   i_bcd6,//显示bcd码字6
    input   wire    [7:0]   i_bcd7,//显示bcd码字7
    input   wire    [7:0]   i_bcd8,
    input   wire    [7:0]   i_bcd9,
    input   wire    [7:0]   i_bcda,


    output  reg     [7:0]   o_ledseg8x8_seg ,//数码管段选
    output  reg     [10:0]   o_ledseg8x8_cs   //数码管片选

);


reg [31:0]  s_cnt_frame;
reg         s_cnt_frame_vaild;

reg [3:0]   s_sel;

reg [7:0]   s_bcd_x;

reg [7:0]   C_LEDSEG_CODE[0:15];

initial begin
    C_LEDSEG_CODE[8'h0]<=8'h3f;
    C_LEDSEG_CODE[8'h1]<=8'h06;
    C_LEDSEG_CODE[8'h2]<=8'h5b;
    C_LEDSEG_CODE[8'h3]<=8'h4f;
    C_LEDSEG_CODE[8'h4]<=8'h66;
    C_LEDSEG_CODE[8'h5]<=8'h6d;
    C_LEDSEG_CODE[8'h6]<=8'h7d;
    C_LEDSEG_CODE[8'h7]<=8'h07;
    C_LEDSEG_CODE[8'h8]<=8'h7f;
    C_LEDSEG_CODE[8'h9]<=8'h6f;
    C_LEDSEG_CODE[8'ha]<=8'h77;
    C_LEDSEG_CODE[8'hb]<=8'h7c;
    C_LEDSEG_CODE[8'hc]<=8'h39;
    C_LEDSEG_CODE[8'hd]<=8'h5e;
    C_LEDSEG_CODE[8'he]<=8'h79;
    C_LEDSEG_CODE[8'hf]<=8'h00;
//小数点：8'h80
//全灭:  8'h00
end

always@(posedge i_clk)begin
    if(s_cnt_frame>=C_FRAME)begin
        s_cnt_frame<=32'd0;
        s_cnt_frame_vaild<=1'b1;
    end
    else begin
        s_cnt_frame<=s_cnt_frame+1'b1;
        s_cnt_frame_vaild<=1'b0;
    end
end

always@(posedge i_clk)begin
    if(s_cnt_frame_vaild)begin
        s_sel<=(s_sel<=4'd10)? (s_sel+1'b1):(4'd0);
    end
end


always@(posedge i_clk)begin
    case(s_sel)
        4'd0:s_bcd_x<=i_bcd0;
        4'd1:s_bcd_x<=i_bcd1;
        4'd2:s_bcd_x<=i_bcd2;
        4'd3:s_bcd_x<=i_bcd3;
        4'd4:s_bcd_x<=i_bcd4;
        4'd5:s_bcd_x<=i_bcd5;
        4'd6:s_bcd_x<=i_bcd6;
        4'd7:s_bcd_x<=i_bcd7;
        4'd8:s_bcd_x<=i_bcd8;
        4'd9:s_bcd_x<=i_bcd9;
        4'ha:s_bcd_x<=i_bcda;
        default:s_bcd_x<=i_bcd0;
    endcase
end

reg    [7:0]   s_ledseg8x8_seg ;
reg    [10:0]   s_ledseg8x8_cs  ; 

always@(posedge i_clk)begin
    case(s_bcd_x)
        8'h0:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h0];
        8'h1:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h1];
        8'h2:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h2];
        8'h3:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h3];
        8'h4:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h4];
        8'h5:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h5];
        8'h6:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h6];
        8'h7:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h7];
        8'h8:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h8];
        8'h9:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'h9];
        8'ha:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'ha];
        8'hb:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'hb];
        8'hc:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'hc];
        8'hd:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'hd];
        8'he:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'he];
        8'hf:s_ledseg8x8_seg<=C_LEDSEG_CODE[8'hf];
        default:s_ledseg8x8_seg<=8'h00;
    endcase
end

always@(posedge i_clk)begin
    case(s_sel)
        3'd0:s_ledseg8x8_cs<=~11'b000_0000_0001;
        3'd1:s_ledseg8x8_cs<=~11'b000_0000_0010;
        3'd2:s_ledseg8x8_cs<=~11'b000_0000_0100;
        3'd3:s_ledseg8x8_cs<=~11'b000_0000_1000;
        3'd4:s_ledseg8x8_cs<=~11'b000_0001_0000;
        3'd5:s_ledseg8x8_cs<=~11'b000_0010_0000;
        3'd6:s_ledseg8x8_cs<=~11'b000_0100_0000;
        3'd7:s_ledseg8x8_cs<=~11'b000_1000_0000;
        4'd8:s_ledseg8x8_cs<=~11'b001_0000_0000;
        4'd9:s_ledseg8x8_cs<=~11'b010_0000_0000;
        4'ha:s_ledseg8x8_cs<=~11'b100_0000_0000;
        default:s_ledseg8x8_cs<=~11'b000_0000_0001;
    endcase
end

always@(posedge i_clk)begin
    o_ledseg8x8_seg<=s_ledseg8x8_seg;
    o_ledseg8x8_cs <=s_ledseg8x8_cs;
end

endmodule

`resetall