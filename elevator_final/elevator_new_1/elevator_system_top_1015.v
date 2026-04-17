/******************************************************************************
 * 电梯系统顶层模块 - 完整复位版本
 * 功能：连接所有子模块，构建完整电梯控制系统
 ******************************************************************************/
module elevator_system_top_1015(
    // 系统时钟和复位
    input system_clock_yy,
    input system_reset_yy,    // 外部复位按钮（低电平复位）
    
    // 外部按键输入 (10个独立按键)
    input ext_key_0_xkn,
    input ext_key_1_xkn,
    input ext_key_2_xkn,
    input ext_key_3_xkn,
    input ext_key_4_xkn,
    input ext_key_5_xkn,
    input ext_key_6_xkn,
    input ext_key_7_xkn,
    input ext_key_8_xkn,
    input ext_key_9_xkn,
    
    // LED显示输出
    output [2:0] up_request_led_out,
    output [3:1] down_request_led_out,
    output [3:0] internal_request_led_out,
    output elevator_up_state_led,
    output elevator_down_state_led,
    output door_open_process_led,
    output seg_sel,           // 数码管位选
    
    // 数码管显示
    output [6:0] seven_seg_display
);

// ============================================================================
// 内部信号声明
// ============================================================================

// 系统复位信号（消抖后）
wire system_rst_n;  // 低电平有效的系统复位

// 消抖后按键信号
wire debounced_key_0;
wire debounced_key_1;
wire debounced_key_2;
wire debounced_key_3;
wire debounced_key_4;
wire debounced_key_5;
wire debounced_key_6;
wire debounced_key_7;
wire debounced_key_8;
wire debounced_key_9;

// 合并后的按键信号
wire [9:0] combined_keys;

// 键盘扫描输出
wire [4:0] scanned_keycode;
wire key_detect_flag;

// 电梯控制输出
wire [2:0] up_req_leds;
wire [3:1] down_req_leds;
wire [3:0] int_req_leds;
wire [5:0] door_leds;
wire elevator_up_sig;
wire elevator_down_sig;
wire door_open_sig;
wire [2:0] current_floor;

// LED反相输出
wire [2:0] up_leds_inv;
wire [3:1] down_leds_inv;
wire [3:0] int_leds_inv;
wire [5:0] door_leds_inv;
wire up_led_inv;
wire down_led_inv;

// ============================================================================
// 模块实例化
// ============================================================================

// ----------------------------------------------------------------------------
// 1. 系统复位模块
// ----------------------------------------------------------------------------
system_debounce_1015 system_reset_module (
    .clk_xkn(system_clock_yy),
    .rst_n_xkn(system_reset_yy),      // 外部复位按钮
    .sys_rst_n_xkn(system_rst_n)      // 消抖后的系统复位
);

// ----------------------------------------------------------------------------
// 2. 按键消抖模块实例化
// ----------------------------------------------------------------------------
button_debounce_1015 debounce_module_0 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_0_xkn),
    .button_ed_xkn(debounced_key_0)
);

button_debounce_1015 debounce_module_1 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_1_xkn),
    .button_ed_xkn(debounced_key_1)
);

button_debounce_1015 debounce_module_2 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_2_xkn),
    .button_ed_xkn(debounced_key_2)
);

button_debounce_1015 debounce_module_3 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_3_xkn),
    .button_ed_xkn(debounced_key_3)
);

button_debounce_1015 debounce_module_4 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_4_xkn),
    .button_ed_xkn(debounced_key_4)
);

button_debounce_1015 debounce_module_5 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_5_xkn),
    .button_ed_xkn(debounced_key_5)
);

button_debounce_1015 debounce_module_6 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_6_xkn),
    .button_ed_xkn(debounced_key_6)
);

button_debounce_1015 debounce_module_7 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_7_xkn),
    .button_ed_xkn(debounced_key_7)
);

button_debounce_1015 debounce_module_8 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_8_xkn),
    .button_ed_xkn(debounced_key_8)
);

button_debounce_1015 debounce_module_9 (
    .clk_xkn(system_clock_yy),
    .button_in_xkn(ext_key_9_xkn),
    .button_ed_xkn(debounced_key_9)
);

// ----------------------------------------------------------------------------
// 3. 信号合并模块
// ----------------------------------------------------------------------------
concat_1015 signal_merger (
    .key_xkn_in0(debounced_key_0),
    .key_xkn_in1(debounced_key_1),
    .key_xkn_in2(debounced_key_2),
    .key_xkn_in3(debounced_key_3),
    .key_xkn_in4(debounced_key_4),
    .key_xkn_in5(debounced_key_5),
    .key_xkn_in6(debounced_key_6),
    .key_xkn_in7(debounced_key_7),
    .key_xkn_in8(debounced_key_8),
    .key_xkn_in9(debounced_key_9),
    .key_xkn_out(combined_keys)
);

// ----------------------------------------------------------------------------
// 4. 键盘扫描模块
// ----------------------------------------------------------------------------
key_scanner_1015 keyboard_scanner (
    .sys_clk_yy(system_clock_yy),
    .key_in_yy(combined_keys),
    .keyvalue_yy(scanned_keycode),
    .flag_yy(key_detect_flag)
);

// ----------------------------------------------------------------------------
// 5. 电梯主控制模块（带复位）
// ----------------------------------------------------------------------------
elevator_control_1015 main_controller (
    .sys_clk_yy(system_clock_yy),
    .sys_rst_n_yy(system_rst_n),        // 添加复位信号
    .keycode_yy(scanned_keycode),
    .key_ready_yy(key_detect_flag),
    .floor_up_indicator_yy(up_req_leds),
    .floor_down_indicator_yy(down_req_leds),
    .internal_request_yy(int_req_leds),
    .moving_up_yy(elevator_up_sig),
    .moving_down_yy(elevator_down_sig),
    .floor_display_yy(current_floor),
    .door_open_indicator_yy(door_open_sig)
);

// ----------------------------------------------------------------------------
// 6. 数码管显示模块（带复位）
// ----------------------------------------------------------------------------
seg_led_static_1015 segment_display_unit (
    .clk_xkn(system_clock_yy),
    .rst_n_xkn(system_rst_n),          // 复位信号
    .num_xkn(current_floor),
	 .door_open_xkn(door_open_sig),
    .seg_led_xkn(seven_seg_display),
    .sel(seg_sel)
);

// ----------------------------------------------------------------------------
// 7. LED反相模块
// ----------------------------------------------------------------------------
fan_3bit_1015 up_led_inverter (
    .in_xkn(up_req_leds),
    .out_xkn(up_leds_inv)
);

fan_3bit_1015 down_led_inverter (
    .in_xkn({down_req_leds}),
    .out_xkn({down_leds_inv})
);

fan_4bit_1015 int_led_inverter (
    .in_xkn(int_req_leds),
    .out_xkn(int_leds_inv)
);

fan_1bit_1015 door_led_inverter (
    .in_xkn(door_open_sig),
    .out_xkn(door_led_inv)
);

fan_1bit_1015 up_state_inverter (
    .in_xkn(elevator_up_sig),
    .out_xkn(up_led_inv)
);

fan_1bit_1015 down_state_inverter (
    .in_xkn(elevator_down_sig),
    .out_xkn(down_led_inv)
);

// ============================================================================
// 输出信号分配
// ============================================================================

assign up_request_led_out = up_leds_inv;
assign down_request_led_out = down_leds_inv[3:1];
assign internal_request_led_out = int_leds_inv;
assign elevator_up_state_led = up_led_inv;
assign elevator_down_state_led = down_led_inv;
assign door_open_process_led =door_led_inv ;

endmodule