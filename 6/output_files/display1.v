module display1(
    input wire clk,          // 扫描时钟（1kHz）
    input wire rst_n,        // 复位
    input wire switch_pulse, // 切换脉冲（1Hz）
    input wire mode_sel,     // 显示模式选择：0=分屏显示，1=滚动显示
    output reg [15:0] row,   // 16行（低电平有效）
    output reg [3:0] col     // 4位列编码
);

reg [15:0] data [0:63];

// 当前显示状态
reg [3:0] scan_cnt;          // 扫描计数（0-15）
reg [1:0] char_idx;          // 汉字索引
reg [5:0] scroll_ptr;        // 滚动指针（0-47）
//计算要显示的列地址
wire [5:0] col_addr;
assign col_addr = (!mode_sel) ? 
                  // 分屏模式：显示当前汉字的列
                  {char_idx, scan_cnt} : 
                  // 滚动模式：从滚动指针开始的列
                  (scroll_ptr+scan_cnt);

integer i;
initial begin
    // 汉字1 - 列0到15
    data[0]  = 16'b0000000000000000;  
    data[1]  = 16'b0000000000000000;  
    data[2]  = 16'b1111111111100010;  
    data[3]  = 16'b0000100100100100;  
    data[4]  = 16'b0000100100101000;  
    data[5]  = 16'b0000100100100000;  
    data[6]  = 16'b0000100100100000;  
    data[7]  = 16'b0000100100111111;  
    data[8]  = 16'b0000100100100000;  
    data[9]  = 16'b0000100100100000;  
    data[10] = 16'b0100100100101000;  
    data[11] = 16'b1000100100100100;  
    data[12] = 16'b0111111111100010;  
    data[13] = 16'b0000000000000000;  
    data[14] = 16'b0000000000000000;  
    data[15] = 16'b0000000000000000;  
    
    // 汉字2 - 列16到31
    data[16] = 16'b0000000000000000;  
    data[17] = 16'b0000000000000010;  
    data[18] = 16'b0000000000000010;  
    data[19] = 16'b0000111111110010;  
    data[20] = 16'b0000010000010010;  
    data[21] = 16'b0000010000010010;  
    data[22] = 16'b0000010000010010;  
    data[23] = 16'b0000111111110010;  
    data[24] = 16'b0000000000000010;  
    data[25] = 16'b0100000000000010;  
    data[26] = 16'b1000000000000010;  
    data[27] = 16'b0111111111111110;  
    data[28] = 16'b0000000000000010;  
    data[29] = 16'b0000000000000010;  
    data[30] = 16'b0000000000000010;  
    data[31] = 16'b0000000000000000;  
    
    // 汉字3 - 列32到47
    data[32] = 16'b0000000000100000;  
    data[33] = 16'b0000000000011000;  
    data[34] = 16'b0000000010001000;  
    data[35] = 16'b0000000010001000;  
    data[36] = 16'b0000000010001000;  
    data[37] = 16'b0100000010001000;  
    data[38] = 16'b1000000010001001;  
    data[39] = 16'b0111111110001110;  
    data[40] = 16'b0000000010001000;  
    data[41] = 16'b0000000010001000;  
    data[42] = 16'b0000000010001000;  
    data[43] = 16'b0000000010001000;  
    data[44] = 16'b0000000010001000;  
    data[45] = 16'b0000000000101000;  
    data[46] = 16'b0000000000011000;  
    data[47] = 16'b0000000000000000;  
    
    // 初始化状态
    scan_cnt = 4'b0000;
    char_idx = 2'b00;
    scroll_ptr = 6'b000000;
    row = 16'hFFFF;
    col = 4'b0000;
end



// 模式控制
always @(posedge switch_pulse or negedge rst_n) begin
    if (!rst_n) begin
        char_idx <= 2'b00;
        scroll_ptr <= 6'b000000;
    end else 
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