module key_debounce_1015(
input sys_clk_xkn ,
input sys_rst_n_xkn ,

input key_xkn , //外部输入的按键值
output reg key_filter_xkn //按键消抖后的值
);

//parameter define
parameter CNT_MAX = 21'd1000000; //消抖时间 20ms

//reg define
reg [20:0] cnt_xkn ;
reg key_d0_xkn; //将按键信号延迟一个时钟周期
reg key_d1_xkn; //将按键信号延迟两个时钟周期

//对按键端口的数据延迟两个时钟周期
always @ (posedge sys_clk_xkn or negedge sys_rst_n_xkn) begin
if(!sys_rst_n_xkn) begin
key_d0_xkn <= 1'b1;
key_d1_xkn <= 1'b1;
end
else begin
key_d0_xkn <= key_xkn;
key_d1_xkn <= key_d0_xkn;
end
end

//按键值消抖
always @ (posedge sys_clk or negedge sys_rst_n) begin
if(!sys_rst_n)
cnt <= 21'd0;
else begin
if(key_d1_xkn != key_d0_xkn) //检测到按键状态发生变化
cnt_xkn <= CNT_MAX; //则将计数器置为 21'd1000_0000，
//即延时 200_0000 * 10ns(1s/100MHz) = 20ms
else begin //如果当前按键值和前一个按键值一样，即按键没有发生变化
if(cnt_xkn > 21'd0) //则计数器递减到 0
cnt_xkn <= cnt_xkn - 21'b1; 
else
cnt_xkn <= 21'd0;
end
end
end

//将消抖后的最终的按键值送出去
always @ (posedge sys_clk_xkn or negedge sys_rst_n_xkn) begin
if(!sys_rst_n_xkn)
key_filter_xkn <= 1'b1;
//在计数器递减到 1 时送出按键值
else if(cnt_xkn == 21'd1)
key_filter_xkn <= key_d1_xkn;
else
key_filter_xkn <= key_filter_xkn;
end

endmodule