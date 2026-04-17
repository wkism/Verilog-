/******************************************************************************
 * 七段数码管静态显示模块 - 支持复位显示横杠
 * 功能：将3位数字转换为七段数码管显示
 * 特点：复位时显示横杠"-"，支持开门闪烁
 ******************************************************************************/
module seg_led_static_1015 (
    input clk_xkn,           // 时钟信号
    input rst_n_xkn,         // 复位信号（低电平有效）
    input [2:0] num_xkn,     // 输入数字（0-7）
	 input door_open_xkn,
    output reg [6:0] seg_led_xkn, // 数码管段选
    output sel               // 数码管位选
);

// 数码管位选（共阳极，低电平选中）
assign sel = 1'b0;  // 选中数码管

// 七段数码管编码表(共阳极)
// 格式：dp,g,f,e,d,c,b,a
// 其中：a是最高位，dp是最低位
localparam [6:0] 
    SEG_0 = 7'b1111110,  // 0
    SEG_1 = 7'b0110000,  // 1
    SEG_2 = 7'b1101101,  // 2
    SEG_3 = 7'b1111001,  // 3
    SEG_4 = 7'b0110011,  // 4
    SEG_5 = 7'b1011011,  // 5
    SEG_6 = 7'b1011111,  // 6
    SEG_7 = 7'b1110000,  // 7
    SEG_8 = 7'b1111111,  // 8
    SEG_9 = 7'b1111011,  // 9
    SEG_DASH = 7'b0000001,  // 横杠"-"（中间一横）
    SEG_OFF = 7'b0000000;   // 全灭

// 闪烁控制寄存器
reg [24:0] blink_counter;  // 约0.5秒周期（50MHz/2^25 ≈ 0.67Hz）
reg blink_state;

// 复位和闪烁计数器
always @(posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn) begin
        blink_counter <= 25'd0;
        blink_state <= 1'b0;
    end
    else begin
        blink_counter <= blink_counter + 1'b1;
        if (blink_counter == 25'd2) begin  // 0.5秒翻转一次25'd25000000
            blink_state <= ~blink_state;
            blink_counter <= 25'd0;
        end
    end
end

// 数码管显示逻辑
always @(posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn) begin
        // 复位时显示横杠
        seg_led_xkn <= SEG_DASH;
    end
    else if (door_open_xkn)begin
			if(blink_state)begin
        // 正常显示逻辑
			  case(num_xkn)
					3'd1: seg_led_xkn <= SEG_1;  // 1楼
					3'd2: seg_led_xkn <= SEG_2;  // 2楼
					3'd3: seg_led_xkn <= SEG_3;  // 3楼
					3'd4: seg_led_xkn <= SEG_4;  // 4楼
					
					default: seg_led_xkn <= SEG_DASH;  // 默认显示横杠
			  endcase
			end
			else begin
				seg_led_xkn<=SEG_OFF;
			end
		end
		else begin
			case(num_xkn)
					3'd1: seg_led_xkn <= SEG_1;  // 1楼
					3'd2: seg_led_xkn <= SEG_2;  // 2楼
					3'd3: seg_led_xkn <= SEG_3;  // 3楼
					3'd4: seg_led_xkn <= SEG_4;  // 4楼
					
					default: seg_led_xkn <= SEG_DASH;  // 默认显示横杠
			  endcase
			end
			
end

endmodule