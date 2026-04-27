module keyboard_scan (
    input        clk_50m,
    input        clk_5khz,
    input        clk_1khz,
    input        rst_n,
    input  [3:0] row,
    output [3:0] col,
    output [4:0] key_code,
    output       key_valid
);

    reg [3:0] col_reg;
    reg [1:0] scan_cnt;      // 扫描列计数器（0-3）
    reg [3:0] row_sync1, row_sync2;  // 行线同步器
    reg [3:0] row_stable;    // 稳定的行线值
    reg [7:0] debounce_cnt;  // 去抖动计数器
    reg [3:0] row_prev;      // 前一次的行线值
    reg key_valid_reg;
    reg [4:0] key_code_reg;

    // 列扫描输出（循环扫描4列）
    always @(posedge clk_5khz or negedge rst_n) begin
        if (!rst_n) begin
            scan_cnt <= 2'b00;
            col_reg <= 4'b1110;  // 第0列激活（低电平有效）
        end
        else begin
            scan_cnt <= scan_cnt + 1'b1;
            case (scan_cnt)
                2'b00: col_reg <= 4'b1110;  // 列0激活
                2'b01: col_reg <= 4'b1101;  // 列1激活
                2'b10: col_reg <= 4'b1011;  // 列2激活
                2'b11: col_reg <= 4'b0111;  // 列3激活
            endcase
        end
    end

    assign col = col_reg;

    // 行线同步（消除亚稳态）
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            row_sync1 <= 4'b1111;
            row_sync2 <= 4'b1111;
        end
        else begin
            row_sync1 <= row;
            row_sync2 <= row_sync1;
        end
    end

    // 去抖动处理
    always @(posedge clk_1khz or negedge rst_n) begin
        if (!rst_n) begin
            debounce_cnt <= 8'd0;
            row_stable <= 4'b1111;
            row_prev <= 4'b1111;
            key_valid_reg <= 1'b0;
            key_code_reg <= 5'b00000;
        end
        else begin
            if (row_sync2 != row_prev) begin
                // 检测到行线变化，启动去抖计数
                debounce_cnt <= 8'd0;
                row_prev <= row_sync2;
            end
            else if (debounce_cnt < 8'd20) begin
                // 去抖延时（20ms）
                debounce_cnt <= debounce_cnt + 1'b1;
            end
            else begin
                // 信号稳定，更新稳定值
                row_stable <= row_sync2;
                
                // 编码按键位置
                if (row_stable != 4'b1111) begin
                    // 有按键被按下
                    key_valid_reg <= 1'b1;
                    // 编码：key_code = row_index * 4 + col_index
                    case ({row_stable, scan_cnt})
                        {4'b1110, 2'b00}: key_code_reg <= 5'd0;   // row0, col0
                        {4'b1110, 2'b01}: key_code_reg <= 5'd1;   // row0, col1
                        {4'b1110, 2'b10}: key_code_reg <= 5'd2;   // row0, col2
                        {4'b1110, 2'b11}: key_code_reg <= 5'd3;   // row0, col3
                        {4'b1101, 2'b00}: key_code_reg <= 5'd4;   // row1, col0
                        {4'b1101, 2'b01}: key_code_reg <= 5'd5;   // row1, col1
                        {4'b1101, 2'b10}: key_code_reg <= 5'd6;   // row1, col2
                        {4'b1101, 2'b11}: key_code_reg <= 5'd7;   // row1, col3
                        {4'b1011, 2'b00}: key_code_reg <= 5'd8;   // row2, col0
                        {4'b1011, 2'b01}: key_code_reg <= 5'd9;   // row2, col1
                        {4'b1011, 2'b10}: key_code_reg <= 5'd10;  // row2, col2
                        {4'b1011, 2'b11}: key_code_reg <= 5'd11;  // row2, col3
                        {4'b0111, 2'b00}: key_code_reg <= 5'd12;  // row3, col0
                        {4'b0111, 2'b01}: key_code_reg <= 5'd13;  // row3, col1
                        {4'b0111, 2'b10}: key_code_reg <= 5'd14;  // row3, col2
                        {4'b0111, 2'b11}: key_code_reg <= 5'd15;  // row3, col3
                        default: key_code_reg <= 5'd0;
                    endcase
                end
                else begin
                    // 没有按键被按下
                    key_valid_reg <= 1'b0;
                end
            end
        end
    end

    assign key_valid = key_valid_reg;
    assign key_code = key_code_reg;

endmodule
