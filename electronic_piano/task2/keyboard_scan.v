// ============================================================
// keyboard_scan.v  —  修正版2（扫描频率5kHz→50kHz）
//
// 修改点：
//   en_5k 分频系数 10000→1000，扫描频率 5kHz→50kHz
//   50kHz远超人耳可听上限(20kHz)，彻底消除扫描产生的"滋滋声"
//   每列激活时间：20us（原来200us），仍远大于列线RC建立时间(<1us）
// ============================================================
module keyboard_scan (
    input        clk_50m,
    input        rst_n,
    input  [3:0] col,       // I_SWC[3:0] 列线 INPUT
    output [3:0] row,       // O_SWR[3:0] 行线 OUTPUT
    output [4:0] key_code,
    output       key_valid
);

    // =========================================================
    // 50kHz扫描使能（原5kHz → 改为50kHz）
    // 50MHz / 1000 = 50kHz，每列激活时间 = 1/50kHz/4 = 5us
    // =========================================================
    reg [9:0] cnt_5k;                          // 10位够用（0~999）
    wire en_5k = (cnt_5k == 10'd999);          // ← 关键修改：9999→999
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n)       cnt_5k <= 10'd0;
        else if (en_5k)   cnt_5k <= 10'd0;
        else              cnt_5k <= cnt_5k + 10'd1;
    end

    // =========================================================
    // 1kHz去抖使能（不变，20ms去抖时间不变）
    // =========================================================
    reg [15:0] cnt_1k;
    wire en_1k = (cnt_1k == 16'd49999);
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n)       cnt_1k <= 16'd0;
        else if (en_1k)   cnt_1k <= 16'd0;
        else              cnt_1k <= cnt_1k + 16'd1;
    end

    // =========================================================
    // 行扫描计数器（由50kHz使能驱动）
    // =========================================================
    reg [1:0] scan_cnt;
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n)     scan_cnt <= 2'd0;
        else if (en_5k) scan_cnt <= scan_cnt + 2'd1;
    end

    // 行输出：逐行拉低
    reg [3:0] row_reg;
    always @(*) begin
        case (scan_cnt)
            2'd0:    row_reg = 4'b1110;
            2'd1:    row_reg = 4'b1101;
            2'd2:    row_reg = 4'b1011;
            2'd3:    row_reg = 4'b0111;
            default: row_reg = 4'b1111;
        endcase
    end
    assign row = row_reg;

    // =========================================================
    // 列线同步（消亚稳态）
    // =========================================================
    reg [3:0] col_sync1, col_sync2;
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            col_sync1 <= 4'b1111;
            col_sync2 <= 4'b1111;
        end else begin
            col_sync1 <= col;
            col_sync2 <= col_sync1;
        end
    end

    // =========================================================
    // 每行列值锁存
    // 每列激活时间5us（50kHz），RC建立时间<1us，采样完全可靠
    // =========================================================
    reg [3:0] col_row0, col_row1, col_row2, col_row3;
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            col_row0 <= 4'b1111;
            col_row1 <= 4'b1111;
            col_row2 <= 4'b1111;
            col_row3 <= 4'b1111;
        end else if (en_5k) begin
            case (scan_cnt)
                2'd0: col_row0 <= col_sync2;
                2'd1: col_row1 <= col_sync2;
                2'd2: col_row2 <= col_sync2;
                2'd3: col_row3 <= col_sync2;
            endcase
        end
    end

    wire [15:0] key_raw = {col_row3, col_row2, col_row1, col_row0};

    // =========================================================
    // 去抖动（20ms，与原来完全相同）
    // =========================================================
    reg [15:0] key_prev, key_stable;
    reg  [4:0] dbnc_cnt;
    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            key_prev   <= 16'hFFFF;
            key_stable <= 16'hFFFF;
            dbnc_cnt   <= 5'd0;
        end else if (en_1k) begin
            if (key_raw != key_prev) begin
                key_prev <= key_raw;
                dbnc_cnt <= 5'd0;
            end else if (dbnc_cnt < 5'd20) begin
                dbnc_cnt <= dbnc_cnt + 5'd1;
            end else begin
                key_stable <= key_raw;
            end
        end
    end

    // =========================================================
    // 优先编码器
    // =========================================================
    reg [4:0] key_code_reg;
    reg       key_valid_reg;
    always @(*) begin
        key_valid_reg = 1'b0;
        key_code_reg  = 5'd0;
             if (!key_stable[0])  begin key_code_reg = 5'd0;  key_valid_reg = 1'b1; end
        else if (!key_stable[1])  begin key_code_reg = 5'd1;  key_valid_reg = 1'b1; end
        else if (!key_stable[2])  begin key_code_reg = 5'd2;  key_valid_reg = 1'b1; end
        else if (!key_stable[3])  begin key_code_reg = 5'd3;  key_valid_reg = 1'b1; end
        else if (!key_stable[4])  begin key_code_reg = 5'd4;  key_valid_reg = 1'b1; end
        else if (!key_stable[5])  begin key_code_reg = 5'd5;  key_valid_reg = 1'b1; end
        else if (!key_stable[6])  begin key_code_reg = 5'd6;  key_valid_reg = 1'b1; end
        else if (!key_stable[7])  begin key_code_reg = 5'd7;  key_valid_reg = 1'b1; end
        else if (!key_stable[8])  begin key_code_reg = 5'd8;  key_valid_reg = 1'b1; end
        else if (!key_stable[9])  begin key_code_reg = 5'd9;  key_valid_reg = 1'b1; end
        else if (!key_stable[10]) begin key_code_reg = 5'd10; key_valid_reg = 1'b1; end
        else if (!key_stable[11]) begin key_code_reg = 5'd11; key_valid_reg = 1'b1; end
        else if (!key_stable[12]) begin key_code_reg = 5'd12; key_valid_reg = 1'b1; end
        else if (!key_stable[13]) begin key_code_reg = 5'd13; key_valid_reg = 1'b1; end
        else if (!key_stable[14]) begin key_code_reg = 5'd14; key_valid_reg = 1'b1; end
        else if (!key_stable[15]) begin key_code_reg = 5'd15; key_valid_reg = 1'b1; end
    end

    assign key_code  = key_code_reg;
    assign key_valid = key_valid_reg;

endmodule