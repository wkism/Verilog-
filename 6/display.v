module display(
    input wire clk,          // 扫描时钟（1kHz）
    input wire rst_n,        // 复位
    input wire switch_pulse, // 切换脉冲（1Hz）
    input wire mode_sel,     // 显示模式选择：0=分屏显示，1=滚动显示
    output reg [15:0] row,   // 16行（低电平有效）
    output reg [3:0] col     // 4位列编码
);

// 汉字列数据存储器 (48列，每列16位)
reg [15:0] data [0:47];

// 当前显示状态
reg [3:0] scan_cnt;          // 扫描计数（0-15）
reg [1:0] char_idx;          // 当前显示的汉字索引（分屏模式用）
reg [5:0] scroll_ptr;        // 滚动指针（0-47）
reg p_reg;                   // 脉冲边沿检测寄存器

// 计算要显示的列地址
wire [5:0] col_addr;
assign col_addr = (!mode_sel) ? 
                  // 分屏模式：显示当前汉字的列
                  {char_idx, scan_cnt} : 
                  // 滚动模式：从滚动指针开始的列（循环）
                  (scroll_ptr + {2'b00, scan_cnt});

// 初始化48列汉字数据
integer i;
initial begin
    // 汉字1 - 列0到15
    data[0]  = 16'b0000000000000000;  // 汉字1列01
    data[1]  = 16'b0000000000000000;  // 汉字1列02
    data[2]  = 16'b1111111111100010;  // 汉字1列03
    data[3]  = 16'b0000100100100100;  // 汉字1列04
    data[4]  = 16'b0000100100101000;  // 汉字1列05
    data[5]  = 16'b0000100100100000;  // 汉字1列06
    data[6]  = 16'b0000100100100000;  // 汉字1列07
    data[7]  = 16'b0000100100111111;  // 汉字1列08
    data[8]  = 16'b0000100100100000;  // 汉字1列09
    data[9]  = 16'b0000100100100000;  // 汉字1列10
    data[10] = 16'b0100100100101000;  // 汉字1列11
    data[11] = 16'b1000100100100100;  // 汉字1列12
    data[12] = 16'b0111111111100010;  // 汉字1列13
    data[13] = 16'b0000000000000000;  // 汉字1列14
    data[14] = 16'b0000000000000000;  // 汉字1列15
    data[15] = 16'b0000000000000000;  // 汉字1列16
    
    // 汉字2 - 列16到31
    data[16] = 16'b0000000000000000;  // 汉字2列01
    data[17] = 16'b0000000000000010;  // 汉字2列02
    data[18] = 16'b0000000000000010;  // 汉字2列03
    data[19] = 16'b0000111111110010;  // 汉字2列04
    data[20] = 16'b0000010000010010;  // 汉字2列05
    data[21] = 16'b0000010000010010;  // 汉字2列06
    data[22] = 16'b0000010000010010;  // 汉字2列07
    data[23] = 16'b0000111111110010;  // 汉字2列08
    data[24] = 16'b0000000000000010;  // 汉字2列09
    data[25] = 16'b0100000000000010;  // 汉字2列10
    data[26] = 16'b1000000000000010;  // 汉字2列11
    data[27] = 16'b0111111111111110;  // 汉字2列12
    data[28] = 16'b0000000000000010;  // 汉字2列13
    data[29] = 16'b0000000000000010;  // 汉字2列14
    data[30] = 16'b0000000000000010;  // 汉字2列15
    data[31] = 16'b0000000000000000;  // 汉字2列16
    
    // 汉字3 - 列32到47
    data[32] = 16'b0000000000100000;  // 汉字3列01
    data[33] = 16'b0000000000011000;  // 汉字3列02
    data[34] = 16'b0000000010001000;  // 汉字3列03
    data[35] = 16'b0000000010001000;  // 汉字3列04
    data[36] = 16'b0000000010001000;  // 汉字3列05
    data[37] = 16'b0100000010001000;  // 汉字3列06
    data[38] = 16'b1000000010001001;  // 汉字3列07
    data[39] = 16'b0111111110001110;  // 汉字3列08
    data[40] = 16'b0000000010001000;  // 汉字3列09
    data[41] = 16'b0000000010001000;  // 汉字3列10
    data[42] = 16'b0000000010001000;  // 汉字3列11
    data[43] = 16'b0000000010001000;  // 汉字3列12
    data[44] = 16'b0000000010001000;  // 汉字3列13
    data[45] = 16'b0000000000101000;  // 汉字3列14
    data[46] = 16'b0000000000011000;  // 汉字3列15
    data[47] = 16'b0000000000000000;  // 汉字3列16
    
    // 初始化状态
    scan_cnt = 4'b0000;
    char_idx = 2'b00;
    scroll_ptr = 6'b000000;
    p_reg = 1'b0;
    row = 16'hFFFF;
    col = 4'b0000;
end

// 检测切换脉冲边沿
reg p_dly;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        p_reg <= 1'b0;
        p_dly <= 1'b0;
    end else begin
        p_dly <= switch_pulse;
        // 检测上升沿
        p_reg <= switch_pulse && !p_dly;
    end
end

// 模式控制逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        char_idx <= 2'b00;
        scroll_ptr <= 6'b000000;
    end else if (p_reg) begin
        if (!mode_sel) begin
            // 分屏模式：切换汉字
            if (char_idx < 2'd2) begin
                char_idx <= char_idx + 2'b01;
            end else begin
                char_idx <= 2'b00;
            end
        end else begin
            // 滚动模式：滚动指针
            if (scroll_ptr < 6'd47) begin
                scroll_ptr <= scroll_ptr + 6'b000001;
            end else begin
                scroll_ptr <= 6'b000000;
            end
        end
    end
end

// 列扫描逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        scan_cnt <= 4'b0000;
        col <= 4'b0000;
        row <= 16'hFFFF;
    end else begin
        // 输出当前列数据
        row <= data[col_addr];
        col <= scan_cnt;
        
        // 更新扫描计数器
        if (scan_cnt < 4'b1111) begin
            scan_cnt <= scan_cnt + 4'b0001;
        end else begin
            scan_cnt <= 4'b0000;
        end
    end
end

endmodule