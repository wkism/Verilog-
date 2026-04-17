`timescale 1ns / 1ps
module test_elevator_1015;

reg sys_clk_yy;
reg sys_rst_n_yy;

// 时钟生成：50MHz (20ns周期)
always #10 sys_clk_yy = ~sys_clk_yy;

// 输入信号
reg [4:0] keycode_yy;
reg key_ready_yy;

// 输出信号
wire [2:0] floor_up_indicator_yy;
wire [3:1] floor_down_indicator_yy;
wire [3:0] internal_request_yy;
wire moving_up_yy;
wire moving_down_yy;
wire [2:0] floor_display_yy;
wire door_open_indicator_yy;

// ============================================================================
// 实例化待测模块
// ============================================================================
elevator_control_1015 uut (
    .sys_clk_yy(sys_clk_yy),
    .sys_rst_n_yy(sys_rst_n_yy),
    
    .keycode_yy(keycode_yy),
    .key_ready_yy(key_ready_yy),
    
    .floor_up_indicator_yy(floor_up_indicator_yy),
    .floor_down_indicator_yy(floor_down_indicator_yy),
    .internal_request_yy(internal_request_yy),
    .moving_up_yy(moving_up_yy),
    .moving_down_yy(moving_down_yy),
    .floor_display_yy(floor_display_yy),
    .door_open_indicator_yy(door_open_indicator_yy)
);

// ============================================================================
// 测试任务定义
// ============================================================================
task press_key;
    input [4:0] key_num;
    begin
        keycode_yy = key_num;
        key_ready_yy = 1'b1;
        #40; // 保持两个时钟周期
        key_ready_yy = 1'b0;
        keycode_yy = 5'd0;
        #100; // 等待一段时间
    end
endtask

task reset_system;
    begin
        sys_rst_n_yy = 1'b0;
        #100;
        sys_rst_n_yy = 1'b1;
        #100;
    end
endtask

task wait_for_door_close;
    begin
        // 等待门关闭（DOOR_HOLD状态结束）
        wait(door_open_indicator_yy == 1'b1);
        #1000; // 模拟5秒门保持时间（简化版）
    end
endtask

// ============================================================================
// 主测试过程
// ============================================================================
initial begin
    // 初始化
    sys_clk_yy = 0;
    sys_rst_n_yy = 1;
    keycode_yy = 5'd0;
    key_ready_yy = 0;
    
    // 开始测试
    $display("==========================================");
    $display("开始电梯控制器仿真测试");
    $display("==========================================");
    
    // 测试1: 复位测试
    $display("\n[测试1] 系统复位测试");
    reset_system();
    
    // 验证复位状态
    if (floor_display_yy == 3'b111) begin
        $display("✓ 复位成功：楼层显示为横杠");
    end else begin
        $display("✗ 复位失败：楼层显示异常");
    end
    
    #200;
    
    // 测试2: 内部呼叫测试
    $display("\n[测试2] 内部呼叫测试");
    $display("模拟从1楼呼叫到3楼");
    
    // 在1楼按3楼内部按钮
    press_key(5'd3); // 3楼内呼
    #500;
    
    // 验证是否开始上行
    if (moving_up_yy == 1'b1) begin
        $display("✓ 电梯开始上行");
    end else begin
        $display("✗ 电梯未启动上行");
    end
    
    // 等待到达3楼
    #2000;
    
    // 测试3: 外部上行呼叫测试
    $display("\n[测试3] 外部上行呼叫测试");
    $display("在2楼按上行按钮");
    
    // 回到1楼
    reset_system();
    #500;
    
    // 在2楼按上行按钮
    press_key(5'd6); // 2楼上呼
    #500;
    
    if (moving_up_yy == 1'b1) begin
        $display("✓ 电梯响应2楼上行呼叫");
    end
    
    // 测试4: 外部下行呼叫测试
    $display("\n[测试4] 外部下行呼叫测试");
    $display("在3楼按下行按钮");
    
    reset_system();
    #500;
    
    // 先将电梯移动到4楼
    press_key(5'd4); // 4楼内呼
    #3000;
    
    // 等待电梯到达4楼
    #2000;
    
    // 在3楼按下行按钮
    press_key(5'd9); // 3楼下呼
    #500;
    
    if (moving_down_yy == 1'b1) begin
        $display("✓ 电梯响应3楼下行呼叫");
    end
    
    // 测试5: 多请求优先级测试
    $display("\n[测试5] 多请求优先级测试");
    $display("同时有多个楼层请求");
    
    reset_system();
    #500;
    
    // 同时设置多个请求
    press_key(5'd2);  // 2楼内呼
    press_key(5'd4);  // 4楼内呼
    press_key(5'd6);  // 2楼上呼
    press_key(5'd10); // 4楼下呼
    
    #1000;
    
    // 验证内部请求指示灯
    $display("内部请求状态：%b", internal_request_yy);
    $display("外部上行请求：%b", floor_up_indicator_yy);
    $display("外部下行请求：%b", floor_down_indicator_yy);
    
    // 测试6: 门开关测试
    $display("\n[测试6] 门开关测试");
    
    reset_system();
    #500;
    
    // 呼叫电梯到当前楼层
    press_key(5'd1); // 1楼内呼
    #1000;
    
    if (door_open_indicator_yy == 1'b1) begin
        $display("✓ 电梯门打开");
    end
    
    // 等待门关闭
    #1500;
    
    if (door_open_indicator_yy == 1'b0) begin
        $display("✓ 电梯门自动关闭");
    end
    
    // 测试7: 边缘情况测试
    $display("\n[测试7] 边缘情况测试");
    $display("测试最高楼层和最低楼层");
    
    reset_system();
    #500;
    
    // 测试4楼下行
    press_key(5'd4); // 先到4楼
    #3000;
    
    press_key(5'd1); // 再从4楼到1楼
    #3000;
    
    // 显示最终状态
    $display("\n==========================================");
    $display("仿真测试完成");
    $display("当前楼层：%d", floor_display_yy);
    $display("上行状态：%b", moving_up_yy);
    $display("下行状态：%b", moving_down_yy);
    $display("门状态：%b", door_open_indicator_yy);
    $display("==========================================");
    
    #1000;
    $finish;
end

// ============================================================================
// 监控信号变化
// ============================================================================


// ============================================================================
// 生成VCD文件用于波形查看
// ============================================================================
initial begin
    $dumpfile("elevator_wave.vcd");
    $dumpvars(0, test_elevator_1015);
end

endmodule