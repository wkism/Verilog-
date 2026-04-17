module elevator_control (CLK_50M,RST_N,keyvalue,keyfinish,led_uprequest_flag,
led_downrequest_flag,led_inrequest_flag,led_door_flag,led_state_up,led_state_down,num,beep_out,led_open_flag,chaozhong,quick_open,quick_close  );
//---------------------------------------------------------------------------
//--	外部端口声明
//---------------------------------------------------------------------------
input                     CLK_50M;
input                     RST_N;
input                     keyfinish;
input	         [4:0]       keyvalue;        //矩阵键盘键值
input                      chaozhong;       //超重按键 如果超重了，则门不会关
input                      quick_open;      //快速关门按键
input                      quick_close;     //快速开门按键
output     wire[2:0]       led_uprequest_flag;//第0位表示1楼  123楼上升的灯标志输出
output     wire[3:1]       led_downrequest_flag;//第0位表示1楼  234楼下降的灯标志输出
output     wire[3:0]       led_inrequest_flag;//第0位表示1楼  1234楼的内部请求
output     wire[5:0]       led_door_flag;      //开门状态灯指示
output     wire            led_state_up;       //电梯上升状态灯指示
output     wire            led_state_down;       //电梯下降状态灯指示
output     reg[2:0]       num;       //电梯所在层数
output     wire           beep_out;       //凤鸣蜂鸣器输出
output     wire           led_open_flag;   //开门过程指示灯
//---------------------------------------------------------------------------
//--	内部端口声明
//---------------------------------------------------------------------------
/////////////////////////////////////////////////////////////////////////////////矩阵键盘转独立按键相关寄存器
reg           [15:0]      key;
reg           [15:0]      key_n1;
reg           [15:0]      key_n2;
wire          [15:0]      key_fin;
/////////////////////////////////////////////////////////////////////////////////分频电梯时钟及蜂鸣器时钟相关寄存器
reg           [23:0]      cnt1;               // 0.25秒时钟分频计数器
reg                       lift_clk;           //电梯状态时钟为0.25秒 
reg           [15:0]      cnt2;               //蜂鸣器分频计数
reg                       beep_clk;           //蜂鸣器震荡频率为1KHZ 
reg           [5:0]       count1;            //关门计数器
/////////////////////////////////////////////////////////////////////////////////用户按键请求寄存器，保障可以处理多个请求
reg           [3:0]	     request_all;
reg           [3:0]	     up_all;
reg           [3:0]       down_all;
/////////////////////////////////////////////////////////////////////////////////状态机
reg           [5:0]       lift_state;         //标示电梯状态 
reg           [5:0]       lift_nextstate;     //标示电梯下一个状态
/////////////////////////////////////////////////////////////////////////////////内部状态
reg                       up_flag;            //标示电梯上升状态
reg                       up_flag_n;          //电梯灯的下一个状态
reg                       down_flag;          //标示电梯下降状态
reg                       down_flag_n;        //电梯灯的下一个状态
reg                       beep_control;       //蜂鸣器控制信号
reg            [5:0]      door_state;         //标示灯的状态
reg            [3:0]      position;           //标示电梯所在楼层 0位表示1楼  1位表示2楼  2位标示三楼
reg            [3:0]      pos_out;            //当前楼层
reg                       clear_up;           //上升状态清除标志 
reg                       clear_down;         //下降状态清除标志
reg                       clear_up_n1;           //上升状态清除标志 
reg                       clear_down_n1;         //下降状态清除标志
reg                       clear_up_n2;           //上升状态清除标志
reg                       clear_down_n2;         //下降状态清除标志
wire                      clear_up_fin;           //上升状态清除标志 
wire                      clear_down_fin;         //下降状态清除标志
reg                       led_opening;            //开门过程指示
reg                       up_down_flag;           //标识电梯前一个状态1为前一个状态是上升
reg                       up_down_flag_n;           //标识电梯前一个状态1为前一个状态是上升
reg                       beep_control_n;           //蜂鸣器下一个状态
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
assign       up_request_flag= &up_all;    //等于1标示有上升请求  
assign       down_request_flag=&down_all;   //等于1标示有下降请求
/////////////////////////////////////////////////////////////////////////////////楼层状态
parameter 
				FLOOR1=4'b0001, 
				FLOOR2=4'b0010, 
				FLOOR3=4'b0100, 
				FLOOR4=4'b1000;
//---------------------------------------------------------------------------
//--	内部参数申明
//---------------------------------------------------------------------------
/////////////////////////////////////////////////////////////////////////////////分频参数
parameter SET_TIME_LIFT = 24'd12_500_000;  //0.25秒时钟分频参数
parameter SET_TIME_BEEP = 16'd50_000;  //1KHZ分频参数
/////////////////////////////////////////////////////////////////////////////////状态机状态   其中有一部分位过渡状态
parameter WAIT = 0,                                                            //有些用了有些没用
			 UP = 1, 
			 DOWN = 2, 
			 OPENDOOR1 = 3, 
			 UPSTOP = 4,       //上升的停下状态  以为着下一个状态要开门了
			 DOWNSTOP  = 5,    //下降的停下状态  意味着下一个状态要开门了
			 CLOSEDOOR1= 6, 
			 UP1 = 7,          //上升的过渡状态
			 UP2 = 8,			 //上升的过渡状态
			 UP3 = 10,			 //上升的过渡状态
			 DOWN1 = 11,		 //下降的过渡状态
			 DOWN2 = 12,       //下降的过渡状态
			 DOWN3 = 13,       //下降的过渡状态
			 OPENDOOR2 = 14,
			 OPENDOORWAIT1=15,  //开门等待过渡态
			 OPENDOORWAIT2=16,  //开门等待过渡态
			 OPENDOORWAIT3=17,  //开门等待过渡态
			 OPENDOORWAIT4=18,  //开门等待过渡态
			 OPENDOORWAIT5=19,  //开门等待过渡态
			 OPENDOORWAIT6=20,  //开门等待过渡态
			 OPENDOORWAIT7=21,  //开门等待过渡态
			 OPENDOORWAIT8=22,  //开门等待过渡态
			 OPENDOORWAIT9=21,  //开门等待过渡态
			 OPENDOORWAIT10=22, //开门等待过渡态
			 OPENDOORWAIT11=23, //开门等待过渡态
			 OPENDOORWAIT12=24, //开门等待过渡态
			 OPENDOORWAIT13=25, //开门等待过渡态
			 OPENDOORWAIT14=26, //开门等待过渡态
			 OPENDOORWAIT15=27, //开门等待过渡态
			 OPENDOORWAIT16=28, //开门等待过渡态
			 OPENDOORWAIT=29,   //开门等待过渡态
			 CLOSEDOOR2= 30,
			 STOPON1=31,
			 UPWAIT=32,         //上升的响应请求后停止
			 DOWNWAIT=33,         //上升的响应请求后停止
			 OPENDOOR=34;
//---------------------------------------------------------------------------
//--	主函数
//---------------------------------------------------------------------------
always @ (posedge CLK_50M or negedge RST_N) begin   //产生电梯状态机方波
    if (!RST_N) begin
        lift_clk <= 1'b0;
        cnt1  <= 24'b0;
    end
    else if(cnt1 ==(SET_TIME_LIFT/2) - 1'b1) begin
        cnt1  <= 24'b0;
        lift_clk <= ~lift_clk;
	 end
	 else 
		cnt1<=cnt1+1;
end
always @ (posedge CLK_50M or negedge RST_N) begin   //产生蜂鸣器方波方波1KHZ
    if (!RST_N) begin
        beep_clk <= 1'b0;
        cnt2  <= 16'b0;
    end
    else if(cnt2 == (SET_TIME_BEEP/2) - 1'b1) begin
		  cnt2 <= 16'b0;
        beep_clk<=~beep_clk;
	 end
	  else
		  cnt2 <=cnt2+1;
end
///////////////////////////////////////////////////////////////////////////////关门计数器
always @ ( posedge lift_clk   ) begin
	if(!RST_N) begin
			count1 <= 0;
	end
		if(lift_nextstate != OPENDOORWAIT)
			count1 <= 0;
		else if(count1 < 17)	
			count1 <= count1 + 1;
		else
			count1 <= 0;
end
///////////////////////////////////////////////矩阵键盘转独立按键
always @ (posedge CLK_50M or negedge RST_N) begin       //////////////////////////矩阵键盘译码器 
   if(!RST_N) begin
		 key <= 16'd0;
	end
	else
		case(keyvalue)
		 5'd0:    key<=16'b0000000000000001;  
		 5'd1:    key<=16'b0000000000000010;   
		 5'd2:    key<=16'b0000000000000100;   
		 5'd3:    key<=16'b0000000000001000;   
		 5'd4:    key<=16'b0000000000010000;   
		 5'd5:    key<=16'b0000000000100000;   
		 5'd6:    key<=16'b0000000001000000;   
		 5'd7:    key<=16'b0000000010000000;   
		 5'd8:    key<=16'b0000000100000000;   
		 5'd9:    key<=16'b0000001000000000;   
		 5'd10:   key<=16'b0000010000000000; 
		 5'd11:   key<=16'b0000100000000000; 
		 5'd12:   key<=16'b0001000000000000; 
		 5'd13:   key<=16'b0010000000000000; 
		 5'd14:   key<=16'b0100000000000000; 
		 5'd15:   key<=16'b1000000000000000;
		 5'b10000: key<=16'b0000000000000000;
	 default:    key<=16'b0000000000000000;
    endcase
end
always @ (posedge CLK_50M or negedge RST_N) begin   //按键的下一个状态
    if (!RST_N) begin
         key_n1<=16'd0;
			key_n2<=16'd0;
    end
	 else begin
			key_n1<=key;
			key_n2<=key_n1;
		end
end
assign key_fin=key_n1&(~key_n2);
always @ (posedge CLK_50M or negedge RST_N) begin   //按键的下一个状态
    if (!RST_N) begin
         clear_up_n1<=1'd0;
			clear_down_n1<=1'd0;
    end
	 else begin
			clear_up_n1<=clear_up;
			clear_down_n1<=clear_down; 
		end
end
assign clear_up_fin=clear_up&~clear_up_n1;        //取清除按键的上升沿
assign clear_down_fin=clear_down&~clear_down_n1;
always @ (posedge CLK_50M or negedge RST_N) begin   //按键的下一个状态
    if (!RST_N) begin
         request_all<=4'd0;
			up_all<=4'd0;
			down_all<=4'd0;
    end
	 else begin
	 if(clear_up) begin
			request_all<=request_all&~pos_out;
			if(pos_out==FLOOR4)
			down_all<=down_all&~pos_out;
			else
			up_all<=up_all&~pos_out;
		   end
	 else if(clear_down) begin
			request_all<=request_all&~pos_out;
			if(pos_out==FLOOR1)
			up_all<=up_all&~pos_out;
			else
			down_all<=down_all&~pos_out;
		   end
	 end
		case(key_fin)
		 16'b0000000000000010:    request_all[0]<=1;//S13
		 16'b0000000000000100:    request_all[1]<=1;//S9
		 16'b0000000000001000:    request_all[2]<=1;//S5
		 16'b0000000000010000:    request_all[3]<=1;//S1
		 16'b0000000000100000:    up_all[0]<=1'b1;//S15
		 16'b0000000001000000:    up_all[1]<=1'b1;//S11
		 16'b0000000010000000:    up_all[2]<=1'b1;//S7
		 16'b0000000100000000:    down_all[1]<=1'b1;//S10
		 16'b0000001000000000:    down_all[2]<=1'b1;//S6
		 16'b0000010000000000:    down_all[3]<=1'b1;//S2
		 //16'b0000010000000000:   key[10]=1'b1;
		 //16'b0000100000000000:   key[11]=1'b1;
		 //16'b0001000000000000:   key[12]=1'b1;
		 //16'b0010000000000000:   key[13]=1'b1;
		 //16'b0100000000000000:   key[14]=1'b1;
		 //16'b1000000000000000:   key[15]=1'b1;
	 default: ;
    endcase  
end

//---------------------------------------------------------------------------
//--	状态机第一段
//---------------------------------------------------------------------------
always @ (posedge lift_clk or negedge RST_N) begin
    if(!RST_N) begin
			lift_state <= WAIT;				//初始状态
	 end
	 else
			lift_state <= lift_nextstate;
end
always @ (posedge lift_clk or negedge RST_N) begin
    if(!RST_N) begin
	 up_down_flag <= 1'b1;				//初始状态电梯在一楼表示上个状态为上升
	 end
	 else
			up_down_flag <= up_down_flag_n;//下一个状态给标志
end
always @ (posedge lift_clk or negedge RST_N) begin   //清除按键指示标志
    if (!RST_N) begin
			clear_up<=0;
			clear_down<=0;
    end
	 else begin
			clear_up<=clear_up_n2;
			clear_down<=clear_down_n2; //n2为下一个状态
		end
end
always @ (posedge lift_clk or negedge RST_N) begin   //灯指示状态机
    if (!RST_N) begin
			up_flag<=0;
			down_flag<=0;
    end
	 else begin
			up_flag<=up_flag_n;
			down_flag<=down_flag_n;
		end
end
always @ (posedge lift_clk or negedge RST_N) begin   //蜂鸣器状态机
    if (!RST_N) begin
			beep_control<=0;
    end
	 else 
	 beep_control<=beep_control_n;

end
//---------------------------------------------------------------------------
//--	状态机第二段
//---------------------------------------------------------------------------	
always @ (*) begin
	case(lift_state)
		WAIT:
			begin
			if(quick_open==1) begin
				lift_nextstate <=OPENDOOR1 ;
				up_down_flag_n<=up_down_flag;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=up_flag;
				down_flag_n<=down_flag;
				beep_control_n<=0;
			end
			else if(up_down_flag==1)begin
					if(((request_all&position)>0)) begin   //有内部请求
						lift_nextstate <= UPSTOP;
						up_down_flag_n<=up_down_flag;//标识状态不变
						up_flag_n<=up_flag;
						down_flag_n<=down_flag;
						clear_down_n2<=0;
						clear_up_n2<=1;
						beep_control_n<=0;
						end
						else if(((up_all&position)>0)) begin   //有外部上升请求
						lift_nextstate <= UPSTOP;
						up_down_flag_n<=1;//标识状态不变
						clear_down_n2<=0;
						clear_up_n2<=1;
						up_flag_n<=1;
						down_flag_n<=0;
						beep_control_n<=0;
					end
				   else if((up_all>position)||(down_all>position)||(request_all>position))begin		//外部请求大于当前层
						lift_nextstate <= UP;
						up_down_flag_n<=1;//标识上一个状态是上升
						clear_down_n2<=0;
						clear_up_n2<=1;
						up_flag_n<=1;
						down_flag_n<=0;
						beep_control_n<=0;
					end
					else if(down_all&position)   //有外部下降请求
					begin
						lift_nextstate <= DOWNSTOP;
						clear_up_n2<=0;
			         clear_down_n2<=1;
						up_down_flag_n<=0;//标识上一个状态不变
						up_flag_n<=0;
						down_flag_n<=1;
						beep_control_n<=0;
					end
					else if(up_all||down_all||request_all)begin				//其他情况
						lift_nextstate <= DOWN;
						up_down_flag_n<=0;
						clear_down_n2<=0;
						clear_up_n2<=0;
						up_flag_n<=0;
						down_flag_n<=1;
						beep_control_n<=0;
					end
					else begin
						lift_nextstate <= WAIT;
						up_down_flag_n<=up_down_flag;
						clear_down_n2<=0;
						clear_up_n2<=0;
						up_flag_n<=0;
						down_flag_n<=0;
						beep_control_n<=0;
						end
					end
			else begin
					if((request_all&position)>0) begin   //有内部请求
						lift_nextstate <= DOWNSTOP;
						up_down_flag_n<=0;//标识状态不变
						clear_down_n2<=1;
						clear_up_n2<=0;
						up_flag_n<=up_flag;
						down_flag_n<=down_flag;
						beep_control_n<=0;
					end
					else if((down_all&position)) begin   //有内部请求
						lift_nextstate <= DOWNSTOP;
						up_down_flag_n<=0;//标识状态不变
						clear_down_n2<=1;
						clear_up_n2<=0;
						up_flag_n<=0;
						down_flag_n<=1;
						beep_control_n<=0;
					end
					else if(((down_all&FLOOR1)<position&&(down_all&FLOOR1))||((down_all&FLOOR2)<position&&(down_all&FLOOR2))
						 ||((down_all&FLOOR3)<position&&(down_all&FLOOR3))||((down_all&FLOOR4)<position&&(down_all&FLOOR4))||
						 ((up_all&FLOOR1)<position&&(up_all&FLOOR1))||((up_all&FLOOR2)<position&&(up_all&FLOOR2))
						 ||((up_all&FLOOR3)<position&&(up_all&FLOOR3))||((up_all&FLOOR4)<position&&(up_all&FLOOR4))||
						 ((request_all&FLOOR1)<position&&(request_all&FLOOR1))||((request_all&FLOOR2)<position&&(request_all&FLOOR2))
						 ||((request_all&FLOOR3)<position&&(request_all&FLOOR3))||((request_all&FLOOR4)<position&&(request_all&FLOOR4)))  begin //外部请求小于当前层
						 lift_nextstate<=DOWN;
						 up_down_flag_n<=0;//标识上一个状态是上升
						 clear_down_n2<=0;
						 clear_up_n2<=0;
						 up_flag_n<=0;
						 down_flag_n<=1;
						 beep_control_n<=0;
					end
					else if(up_all&position)   //有外部上升请求
					begin
						lift_nextstate <= UPSTOP;
						clear_up_n2<=0;
			         clear_down_n2<=1;
						up_down_flag_n<=1;//标识上一个状态不变
						up_flag_n<=1;
						down_flag_n<=0;
						beep_control_n<=0;
					end
					else if(up_all||down_all||request_all) begin
						 lift_nextstate<=UP;
						 up_down_flag_n<=1;//标识上一个状态是上升
						 clear_down_n2<=0;
						 clear_up_n2<=0;
						 up_flag_n<=1;
						 down_flag_n<=0;
						 beep_control_n<=0;
					end
					else  begin
				       lift_nextstate<=WAIT;
						 up_down_flag_n<=up_down_flag;//标识上一个状态是上升
						 clear_down_n2<=0;
						 clear_up_n2<=0;
						 up_flag_n<=0;
						 down_flag_n<=0;
						 beep_control_n<=0;
					end
			end
						 
		end
		UP:                        //上升的过渡状态
			begin
				lift_nextstate <= UP1;
				up_down_flag_n<=1;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=1;
				down_flag_n<=0;
				beep_control_n<=0;
         end
		UP1:                        //上升的过渡状态
			begin
				lift_nextstate <= UP2;
				up_down_flag_n<=1;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=1;
				down_flag_n<=0;
				beep_control_n<=0;
         end
		UP2:                        //上升的过渡状态
			begin
				lift_nextstate <= UP3;
				up_down_flag_n<=1;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=1;
				down_flag_n<=0;
				beep_control_n<=0;
         end 	
		UP3:                        //上升的最后一个状态
			begin
                	  if((request_all&position)||(up_all&position)) begin		//内部或外部请求
						         if(position==FLOOR4) begin
										lift_nextstate <= DOWNSTOP;
										up_down_flag_n <=1;
										clear_down_n2<=0;
										clear_up_n2<=1;
										up_flag_n<=0;
										down_flag_n<=1;
										beep_control_n<=1;
										end
									else begin
										lift_nextstate <= UPSTOP;
										up_down_flag_n <=1;
										clear_down_n2<=0;
										clear_up_n2<=1;
										up_flag_n<=1;
										down_flag_n<=0;
										beep_control_n<=1;
									end
						  end
                   
						  else if((request_all>position)||(up_all>position))	begin	//内部或外部请求大于当前层
                           lift_nextstate <= UP;
									up_down_flag_n <=1;
									clear_down_n2<=0;
									clear_up_n2<=1;
									up_flag_n<=1;
				               down_flag_n<=0;
									beep_control_n<=0;
								end
									
                    else if(down_all>0)								//外部下降请求
                        begin
                            if((down_all>position)&&((down_all^position)>position)) begin	//外部下降请求大于当前层
                                lift_nextstate <= UP;
										  up_down_flag_n<=0;
										  clear_down_n2<=0;
											clear_up_n2<=0;
											up_flag_n<=1;
				                     down_flag_n<=0;
											beep_control_n<=0;
										end
                            else if((down_all&position)||(position<FLOOR4)) begin 			//外部下降等于大于当前层，并且小于4层（最高层）  灯的状态翻转
                                lift_nextstate <= DOWNSTOP;
										  up_down_flag_n<=1;
										  clear_down_n2<=0;
											clear_up_n2<=1;
											up_flag_n<=0;
				                     down_flag_n<=1;
											beep_control_n<=1;
										end
                            else if((down_all&position)&&(position==FLOOR4))begin		//外部下降等于大于当前层，并且小于4层（最高层）  灯的状态翻转
                                lift_nextstate <= DOWNSTOP;
										  up_down_flag_n<=0;
										  clear_down_n2<=1;
										  clear_up_n2<=0;
										  up_flag_n<=0;
				                    down_flag_n<=1;
										  beep_control_n<=1;
										end
										  
                            else begin
                                lift_nextstate <= DOWN;
										  up_down_flag_n <=0;
										  clear_down_n2<=0;
										  clear_up_n2<=0;
										  up_flag_n<=0;
				                    down_flag_n<=1;
										  beep_control_n<=1;
										end
                          end
                    else if(request_all||up_all) begin
								lift_nextstate <= DOWN;
								up_down_flag_n<=0;
								clear_down_n2<=0;
								clear_up_n2<=0;
								up_flag_n<=0;
				             down_flag_n<=1;
								 beep_control_n<=1;
							end
								
                    else begin
                                lift_nextstate <= WAIT;
										  up_down_flag_n<=up_down_flag;
										  clear_down_n2<=0;
										  clear_up_n2<=0;
										  up_flag_n<=0;
				                    down_flag_n<=0;
								end

                end	
		DOWN:                        //下降的过渡状态
			begin
				lift_nextstate <= DOWN1; 
				up_down_flag_n<=0;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=0;
				down_flag_n<=1;
				beep_control_n<=0;
         end
		DOWN1:                        //下降的过渡状态
			begin
				lift_nextstate <= DOWN2; 
				up_down_flag_n<=0;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=0;
				down_flag_n<=1;
				beep_control_n<=0;
         end
		DOWN2:                        //下降的过渡状态
			begin
				lift_nextstate <= DOWN3; 
				up_down_flag_n<=0;
				clear_down_n2<=0;
				clear_up_n2<=0;
				up_flag_n<=0;
				down_flag_n<=1;
				beep_control_n<=0;
         end 
      DOWN3:                       //下降的最后一个状态
		 begin
             		if((request_all&position)||(down_all&position)) begin 		//内外部有下降请求
								if(position==FLOOR1) begin
                        lift_nextstate <= UPSTOP;
								up_down_flag_n<=0;
								clear_down_n2<=1;
						      clear_up_n2<=0;
								up_flag_n<=1;
				            down_flag_n<=0;
								beep_control_n<=1;
								end
								else begin
                        lift_nextstate <= DOWNSTOP;
								up_down_flag_n<=0;
								clear_down_n2<=1;
						      clear_up_n2<=0;
								up_flag_n<=0;
				            down_flag_n<=1;
								beep_control_n<=1;
								end
							end
                   else if(((request_all&FLOOR1)<position&&(request_all&FLOOR1))||((request_all&FLOOR2)<position&&(request_all&FLOOR2))
						 ||((request_all&FLOOR3)<position&&(request_all&FLOOR3))||((request_all&FLOOR4)<position&&(request_all&FLOOR4))||
						 ((down_all&FLOOR1)<position&&(down_all&FLOOR1))||((down_all&FLOOR2)<position&&(down_all&FLOOR2))
						 ||((down_all&FLOOR3)<position&&(down_all&FLOOR3))||((down_all&FLOOR4)<position&&(down_all&FLOOR4))) begin //内部请求小于当前楼层
								clear_down_n2<=0;
						      clear_up_n2<=0;
                        lift_nextstate <= DOWN;
								up_down_flag_n<=1;
								up_flag_n<=0;
				            down_flag_n<=1;
								beep_control_n<=0;
							end
                    else if(up_all>0)				//外部上升请求
                        begin
                            if(((up_all&FLOOR1)<position&&(up_all&FLOOR1))||((up_all&FLOOR2)<position&&(up_all&FLOOR2))
									 ||((up_all&FLOOR3)<position&&(up_all&FLOOR3))||((up_all&FLOOR4)<position&&(up_all&FLOOR4))) begin
											up_down_flag_n<=0;
                                lift_nextstate <= DOWN;
										  clear_down_n2<=0;
						              clear_up_n2<=0;
										  up_flag_n<=0;
				                    down_flag_n<=1;
										  beep_control_n<=0;
									end
                            else if((up_all&position)&&(position>FLOOR1)) begin   //此处灯状态翻转
                                lift_nextstate <= UPSTOP;
										  up_down_flag_n<=0;
										  clear_down_n2<=0;
						              clear_up_n2<=1;
										  up_flag_n<=1;
				                    down_flag_n<=0;
										  beep_control_n<=1;
										end
                            else if((up_all&position)&&(position==FLOOR1)) begin  //此处灯翻转
											up_down_flag_n<=1;
                                 lift_nextstate <= UPSTOP;
										   clear_down_n2<=0;
						               clear_up_n2<=1;
											up_flag_n<=1;
				                     down_flag_n<=0;
											beep_control_n<=1;
										end
                            else begin
                                lift_nextstate <= UP;
										  up_down_flag_n<=1;
										  clear_down_n2<=0;
						              clear_up_n2<=0;
										  up_flag_n<=1;
				                    down_flag_n<=0;
										  beep_control_n<=0;
										end
                          end
                      else if(request_all||down_all) begin
									up_down_flag_n<=1;
                           lift_nextstate <= UP;
								   clear_down_n2<=0;
						         clear_up_n2<=0;
									up_flag_n<=1;
				               down_flag_n<=0;
									beep_control_n<=0;
								  end
                      else begin
								up_down_flag_n<=1;
                        lift_nextstate <= WAIT;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=1;
				            down_flag_n<=0;
								beep_control_n<=0;
								end
                end
		UPSTOP:
                begin
							lift_nextstate <= OPENDOOR;
							up_down_flag_n<=1;
							clear_down_n2<=0;
						   clear_up_n2<=0;
							up_flag_n<=up_flag;
				         down_flag_n<=down_flag;
							beep_control_n<=0;
                end
		DOWNSTOP:
                begin
							lift_nextstate <= OPENDOOR;
							up_down_flag_n<=0;
							clear_down_n2<=0;
						   clear_up_n2<=0;
							up_flag_n<=up_flag;
				         down_flag_n<=down_flag;
							beep_control_n<=0;
                end
		OPENDOOR:
                begin
							lift_nextstate <= OPENDOOR1;
							up_down_flag_n<=up_down_flag;
							clear_down_n2<=0;
						   clear_up_n2<=0;
							up_flag_n<=up_flag;
				         down_flag_n<=down_flag;
							beep_control_n<=0;
                end
		OPENDOOR1:
                begin
							if((up_flag_n==1)&&((up_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=1;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if((down_flag_n==1)&&((down_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=1;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else begin
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                end
		OPENDOOR2:
                begin
							if((up_flag_n==1)&&((up_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=1;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if((down_flag_n==1)&&((down_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=1;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else begin
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                end
		OPENDOORWAIT:
                begin
							if((up_flag_n==1)&&((up_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=1;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if((down_flag_n==1)&&((down_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=1;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if(chaozhong==1) begin
								lift_nextstate<=OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if(quick_close==1) begin
								lift_nextstate<=CLOSEDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if(quick_open==1) begin
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
					      else if(count1 <16)  begin//4S计时
								lift_nextstate <= OPENDOORWAIT;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                     else begin
								lift_nextstate <= CLOSEDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                end
		CLOSEDOOR2:
                begin
							if((up_flag_n==1)&&((up_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=1;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if((down_flag_n==1)&&((down_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=1;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
					      else if(quick_open==1) begin
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else begin
								up_down_flag_n<=up_down_flag;
								lift_nextstate <= CLOSEDOOR1;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                end
		CLOSEDOOR1:
                begin
						  if((up_flag_n==1)&&((up_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=0;
								clear_up_n2<=1;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else if((down_flag_n==1)&&((down_all&position)||(request_all&position))) begin  //开门过程中有请求清除标志位
								lift_nextstate <= OPENDOOR2;
								up_down_flag_n<=up_down_flag;
								clear_down_n2<=1;
								clear_up_n2<=0;
								up_flag_n<=up_flag;
								down_flag_n<=down_flag;
								beep_control_n<=0;
							end
						   else if(quick_open==1) begin
								up_down_flag_n<=up_down_flag;
								lift_nextstate <= OPENDOOR1;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
							else begin
								up_down_flag_n<=up_down_flag;
								lift_nextstate <= WAIT;
								clear_down_n2<=0;
						      clear_up_n2<=0;
								up_flag_n<=up_flag;
				            down_flag_n<=down_flag;
								beep_control_n<=0;
							end
                end			 
		default: begin
						lift_nextstate <= WAIT;
						up_down_flag_n<=up_down_flag;
						clear_down_n2<=0;
						clear_up_n2<=0;
						up_flag_n<=up_flag;
				      down_flag_n<=down_flag;
						beep_control_n<=0;
					end
		endcase		
end 
//***************************************  状态机第三段 *****************************************************//
always @ (posedge lift_clk or negedge RST_N) begin
    if(!RST_N) begin
			  position<=FLOOR1;
			  door_state<=6'b000000;
			  led_opening<=1'b0;
			   end

	 else begin
		case(lift_nextstate)
			WAIT:
				begin
					position<=position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			UP:
				begin
					position<=position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			UP1:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			UP2:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			UP3:
				begin
					position<= position<<1'b1;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			DOWN:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			DOWN1:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			DOWN2:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end	
			DOWN3:
				begin
					position<= position>>1;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end 
			UPSTOP:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			DOWNSTOP:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			OPENDOOR:
				begin
					position<= position;
					door_state<=6'b000000;
					led_opening<=1'b0;
				end
			OPENDOOR1:
				begin
					position<= position;
					door_state<=6'b001100;
					led_opening<=1'b1;
				end
			OPENDOOR2:
				begin
					position<= position;
					door_state<=6'b011110;
					led_opening<=1'b1;
				end
			OPENDOORWAIT:
				begin
					position<= position;
					door_state<=6'b111111;
					led_opening<=1'b1;
				end
			CLOSEDOOR2:
				begin
					position<= position;
					door_state<=6'b011110;
					led_opening<=1'b1;
				end 
			CLOSEDOOR1:
				begin
					position<= position;
					door_state<=6'b001100;
					led_opening<=1'b1;
				end 
         default:;
		endcase
	end
end
//////////////////////////////////////////////////////////////////输出楼层  此处输出楼层应比position慢一个状态
always @ (posedge lift_clk or negedge RST_N) begin
    if(!RST_N) begin
			pos_out <= 4'b1;				//初始状态
	 end
	 else
			pos_out <= position;
end
always @(pos_out) begin	           //段选
        case(pos_out)
            4'b0001 :num=3'd1;
            4'b0010 :num=3'd2;
            4'b0100 :num=3'd3;
            4'b1000 :num=3'd4;
				default:;
        endcase
    end
assign led_open_flag=led_opening;
assign beep_out=chaozhong;
assign led_uprequest_flag={up_all[2],up_all[1],up_all[0]};//第0位表示1楼  123楼上升的灯标志输出
assign led_downrequest_flag={down_all[3],down_all[2],down_all[1]};//第0位表示1楼  234楼下降的灯标志输出
assign led_inrequest_flag=request_all;//第0位表示1楼  1234楼的内部请求
assign led_door_flag=door_state;      //开门状态灯指示
assign led_state_up=up_flag;       //电梯上升状态灯指示
assign led_state_down=down_flag;
endmodule 