/******************************************************************************
 * 电梯控制主模块 - 修复版本（无函数调用）
 * 功能：四层电梯状态机控制
 * 输入：键盘编码、按键完成标志、复位信号
 * 输出：LED状态、楼层显示
 ******************************************************************************/
module elevator_control_1015 (
    // 系统时钟和复位
    input sys_clk_yy,
    input sys_rst_n_yy,      // 低电平复位
    
    // 键盘输入
    input [4:0] keycode_yy,
    input key_ready_yy,
    
    // 系统输出
    output reg [2:0] floor_up_indicator_yy,
    output reg [3:1] floor_down_indicator_yy,
    output reg [3:0] internal_request_yy,
    output reg moving_up_yy,
    output reg moving_down_yy,
    output reg [2:0] floor_display_yy,
    output reg door_open_indicator_yy
);

// ============================================================================
// 参数定义
// ============================================================================
localparam F1 = 4'b0001;  // 1楼
localparam F2 = 4'b0010;  // 2楼
localparam F3 = 4'b0100;  // 3楼
localparam F4 = 4'b1000;  // 4楼

// 电梯状态编码
localparam [3:0] 
    STANDBY      = 4'h0,  // 待机
    ASCEND_1     = 4'h1,  // 上行第1拍
    ASCEND_2     = 4'h2,  // 上行第2拍
    ASCEND_3     = 4'h3,  // 上行第3拍
    DESCEND_1    = 4'h4,  // 下行第1拍
    DESCEND_2    = 4'h5,  // 下行第2拍
    DESCEND_3    = 4'h6,  // 下行第3拍
    ARRIVE_UP    = 4'h7,  // 上行到达
    ARRIVE_DOWN  = 4'h8,  // 下行到达
	 ARRIVE_CURRENT = 4'h9,  // 当前楼层到达
    DOOR_HOLD    = 4'hb; // 门保持

// 时间参数（50MHz时钟，3秒=150M周期，5秒=250M周期）
localparam [31:0] FLOOR_TIME = 32'd2;  // 3秒，，32'd150_000_000
localparam [31:0] DOOR_TIMEOUT = 32'd2; // 5秒，，32'd250_000_000

// ============================================================================
// 内部寄存器
// ============================================================================
reg [3:0] cur_state;      // 当前状态
reg [3:0] next_state;     // 下一状态
reg [3:0] cur_position;   // 当前位置(one-hot)
reg [31:0] move_counter;  // 移动计时器
reg [31:0] door_counter;  // 门计时器

// 请求寄存器
reg [3:0] internal_req;   // 内部请求
reg [3:0] external_up;    // 外部上行请求
reg [3:0] external_down;  // 外部下行请求

// 键盘处理
reg [15:0] key_raw;
reg [15:0] key_prev;
wire [15:0] key_pulse;

// 辅助信号
wire has_higher_request;
wire has_lower_request;
wire should_stop_ascending;
wire should_stop_descending;
wire has_higher_down_request;
wire has_lower_up_request;

// ============================================================================
// 辅助逻辑计算
// ============================================================================

// 计算是否有更高楼层请求
assign has_higher_request = 
    (cur_position == F1 && ((internal_req & 4'b1110) != 0 || 
                           (external_up & 4'b1110) != 0 || 
                           (external_down & 4'b1110) != 0)) ||
    (cur_position == F2 && ((internal_req & 4'b1100) != 0 || 
                           (external_up & 4'b1100) != 0 || 
                           (external_down & 4'b1100) != 0)) ||
    (cur_position == F3 && ((internal_req & 4'b1000) != 0 || 
                           (external_up & 4'b1000) != 0 || 
                           (external_down & 4'b1000) != 0));

// 计算是否有更低楼层请求
assign has_lower_request = 
    (cur_position == F4 && ((internal_req & 4'b0111) != 0 || 
                           (external_up & 4'b0111) != 0 || 
                           (external_down & 4'b0111) != 0)) ||
    (cur_position == F3 && ((internal_req & 4'b0011) != 0 || 
                           (external_up & 4'b0011) != 0 || 
                           (external_down & 4'b0011) != 0)) ||
    (cur_position == F2 && ((internal_req & 4'b0001) != 0 || 
                           (external_up & 4'b0001) != 0 || 
                           (external_down & 4'b0001) != 0));

// 计算上行是否需要停止
assign should_stop_ascending = 
    ((internal_req & cur_position) != 0) || 
    ((external_up & cur_position) != 0)|| ((external_down & cur_position)!=0 && ~has_higher_request)  ;

// 计算下行是否需要停止
assign should_stop_descending = 
    ((internal_req & cur_position) != 0) || 
    ((external_down & cur_position) != 0)||((external_up & cur_position)!=0 && ~has_lower_request);

// ============================================================================
// 复位和初始化逻辑
// ============================================================================
always @(posedge sys_clk_yy or negedge sys_rst_n_yy) begin
    if (!sys_rst_n_yy) begin
        // 复位所有寄存器
        cur_state <= STANDBY;
        cur_position <= F1;      // 复位到1楼
        internal_req <= 4'b0000;
        external_up <= 4'b0000;
        external_down <= 4'b0000;
        move_counter <= 32'd0;
        door_counter <= 32'd0;
        key_raw <= 16'h0000;
        key_prev <= 16'h0000;
        
        // 复位输出信号
        floor_up_indicator_yy <= 3'b000;
        floor_down_indicator_yy <= 3'b000;
        internal_request_yy <= 4'b0000;
      //   moving_up_yy <= 1'b0;
       // moving_down_yy <= 1'b0;
        floor_display_yy <= 3'b111;  // 复位时显示特殊值（横杠）
        //door_open_indicator_yy <= 1'b0;
    end
    else begin
        cur_state <= next_state;
        
        // 键盘输入同步
        case(keycode_yy)
            5'd1:  key_raw <= 16'h0002;  // 1楼内呼
            5'd2:  key_raw <= 16'h0004;  // 2楼内呼
            5'd3:  key_raw <= 16'h0008;  // 3楼内呼
            5'd4:  key_raw <= 16'h0010;  // 4楼内呼
            5'd5:  key_raw <= 16'h0020;  // 1楼上呼
            5'd6:  key_raw <= 16'h0040;  // 2楼上呼
            5'd7:  key_raw <= 16'h0080;  // 3楼上呼
            5'd8:  key_raw <= 16'h0100;  // 2楼下呼
            5'd9:  key_raw <= 16'h0200;  // 3楼下呼
            5'd10: key_raw <= 16'h0400;  // 4楼下呼
            default: key_raw <= 16'h0000;
        endcase
        
        key_prev <= key_raw;
        
        // 移动计时器
        if (cur_state == ASCEND_1 || cur_state == ASCEND_2 || 
            cur_state == DESCEND_1 || cur_state == DESCEND_2) begin
            if (move_counter < FLOOR_TIME)
                move_counter <= move_counter + 1'b1;
            else
                move_counter <= 32'd0;
        end else begin
            move_counter <= 32'd0;
        end
        
        // 门计时器
        if (cur_state == DOOR_HOLD) begin
            if (door_counter < DOOR_TIMEOUT)
                door_counter <= door_counter + 1'b1;
            else
                door_counter <= DOOR_TIMEOUT;  // 保持最大值
        end else begin
            door_counter <= 32'd0;
        end
        
        // 楼层更新逻辑
        if (cur_state == ASCEND_2 && move_counter >= FLOOR_TIME) begin
            case(cur_position)
                F1: cur_position <= F2;
                F2: cur_position <= F3;
                F3: cur_position <= F4;
                default: cur_position <= cur_position;
            endcase
        end
        else if (cur_state == DESCEND_2 && move_counter >= FLOOR_TIME) begin
            case(cur_position)
                F4: cur_position <= F3;
                F3: cur_position <= F2;
                F2: cur_position <= F1;
                default: cur_position <= cur_position;
            endcase
        end
        
        // 请求处理
        if (key_ready_yy) begin
            // 记录内部请求
            if (key_pulse[1]) internal_req[0] <= 1'b1;
            if (key_pulse[2]) internal_req[1] <= 1'b1;
            if (key_pulse[3]) internal_req[2] <= 1'b1;
            if (key_pulse[4]) internal_req[3] <= 1'b1;
            
            // 记录外部上行请求
            if (key_pulse[5]) external_up[0] <= 1'b1;
            if (key_pulse[6]) external_up[1] <= 1'b1;
            if (key_pulse[7]) external_up[2] <= 1'b1;
            
            // 记录外部下行请求
            if (key_pulse[8])  external_down[1] <= 1'b1;
            if (key_pulse[9])  external_down[2] <= 1'b1;
            if (key_pulse[10]) external_down[3] <= 1'b1;
        end
        
        if (cur_state == ARRIVE_UP || cur_state == ARRIVE_DOWN || cur_state == ARRIVE_CURRENT) begin
			 internal_req <= internal_req & ~cur_position;
			 external_up <= external_up & ~cur_position;
			 external_down <= external_down & ~cur_position;
		end
        
        
        // 楼层显示逻辑
        // 复位时显示横杠（特殊编码111），运行时显示楼层
        case(cur_position)
            F1: floor_display_yy <= 3'd1;
            F2: floor_display_yy <= 3'd2;
            F3: floor_display_yy <= 3'd3;
            F4: floor_display_yy <= 3'd4;
            default: floor_display_yy <= 3'd1;
        endcase
        
        // 请求指示灯输出
        floor_up_indicator_yy <= external_up[2:0];
        floor_down_indicator_yy <= external_down[3:1];
        internal_request_yy <= internal_req;
    end
end

assign key_pulse = key_raw & ~key_prev;

// ============================================================================
// 状态机次态逻辑（组合逻辑）
// ============================================================================
always @(*) begin
    // 默认保持当前状态
    //next_state = cur_state;
   // moving_up_yy = 1'b0;
   // moving_down_yy = 1'b0;
    //door_open_indicator_yy = 1'b0;
    
    if (!sys_rst_n_yy) begin
        next_state = STANDBY;
        moving_up_yy = 1'b0;
        moving_down_yy = 1'b0;
        door_open_indicator_yy = 1'b0;
    end
    else begin
        case(cur_state)
            STANDBY: begin
                // 检查当前楼层是否有请求
                if ((internal_req & cur_position) != 0 || 
                    (external_up & cur_position) != 0 || 
                    (external_down & cur_position) != 0) begin
                        next_state = ARRIVE_CURRENT;
                        moving_up_yy = 1'b0;
								moving_down_yy = 1'b0;
								door_open_indicator_yy = 1'b0;
                    
                end
                // 检查上层请求
                else if (has_higher_request) begin
                    next_state = ASCEND_1;
                    moving_up_yy = 1'b1;
						  moving_down_yy = 1'b0;
						  door_open_indicator_yy = 1'b0;
                end
                // 检查下层请求
                else if (has_lower_request) begin
                    next_state = DESCEND_1;
                    moving_down_yy = 1'b1;
						  door_open_indicator_yy = 1'b0;
                end
					 else next_state=cur_state;
            end
            
            ASCEND_1: begin
                moving_up_yy = 1'b1;
					 moving_down_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                next_state = ASCEND_2;
            end
            
            ASCEND_2: begin
                moving_up_yy = 1'b1;
					 moving_down_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                if (move_counter >= FLOOR_TIME)
                    next_state = ASCEND_3;
					else   next_state=cur_state;
            end
            
            ASCEND_3: begin
                moving_up_yy = 1'b1;
					 moving_down_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                if (should_stop_ascending)
                    next_state = ARRIVE_UP;
                else if (has_higher_request)
                    next_state = ASCEND_1;
                else
                    next_state = cur_state;
            end
            
            DESCEND_1: begin
                moving_down_yy = 1'b1;
					 moving_up_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                next_state = DESCEND_2;
            end
            
            DESCEND_2: begin
                moving_down_yy = 1'b1;
					 moving_up_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                if (move_counter >= FLOOR_TIME)
                    next_state = DESCEND_3;
					else  next_state=cur_state;
            end
            
            DESCEND_3: begin
                moving_down_yy = 1'b1;
					 moving_up_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                if (should_stop_descending)
                    next_state = ARRIVE_DOWN;
                else if (has_lower_request)
                    next_state = DESCEND_1;
                else
                    next_state = cur_state;
            end
            
            ARRIVE_UP: begin
                moving_up_yy = 1'b0;
					 moving_down_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                next_state = DOOR_HOLD;
            end
            
            ARRIVE_DOWN: begin
                moving_down_yy = 1'b0;
					 moving_up_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
                next_state = DOOR_HOLD;
            end
            
            DOOR_HOLD: begin
                door_open_indicator_yy = 1'b1;
					 moving_up_yy = 1'b0;
					 moving_down_yy = 1'b0;
                if (door_counter >= DOOR_TIMEOUT)
                    next_state = STANDBY;
					 else
					     next_state=cur_state;
            end
				ARRIVE_CURRENT: begin
				 moving_up_yy = 1'b0;
				 moving_down_yy = 1'b0;
				 door_open_indicator_yy = 1'b0;
				 next_state = DOOR_HOLD;  // 然后开门
			    end
            
            
            default: begin
                next_state = STANDBY;
					 moving_up_yy = 1'b0;
					 moving_down_yy = 1'b0;
					 door_open_indicator_yy = 1'b0;
            end
        endcase
    end
end

endmodule