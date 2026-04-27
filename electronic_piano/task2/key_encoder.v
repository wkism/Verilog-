module key_encoder (
    input  [4:0] key_code,
    input        key_valid,
    output [4:0] note_addr,
    output       note_valid
);
    // 按键到音符地址的映射
    // 4×4矩阵键盘：16个键对应16个音符（含3个八度中的16个音名）
    // 布局说明（行×列，低电平激活）：
    //   key 0  (行0列0) → L1  addr=0    key 1  (行1列0) → L2  addr=1
    //   key 2  (行2列0) → L3  addr=2    key 3  (行3列0) → L4  addr=3
    //   key 4  (行0列1) → L5  addr=4    key 5  (行1列1) → L6  addr=5
    //   key 6  (行2列1) → L7  addr=6    key 7  (行3列1) → M1  addr=7
    //   key 8  (行0列2) → M2  addr=8    key 9  (行1列2) → M3  addr=9
    //   key 10 (行2列2) → M4  addr=10   key 11 (行3列2) → M5  addr=11
    //   key 12 (行0列3) → M6  addr=12   key 13 (行1列3) → M7  addr=13
    //   key 14 (行2列3) → H1  addr=14   key 15 (行3列3) → H2  addr=15
    // 如实际键盘扫描顺序与音符期望顺序不同，修改下方case即可
 
    reg [4:0] note_addr_reg;
    always @(*) begin
        case (key_code)
            5'd0:    note_addr_reg = 5'd0;   // L1
            5'd1:    note_addr_reg = 5'd1;   // L2
            5'd2:    note_addr_reg = 5'd2;   // L3
            5'd3:    note_addr_reg = 5'd3;   // L4
            5'd4:    note_addr_reg = 5'd4;   // L5
            5'd5:    note_addr_reg = 5'd5;   // L6
            5'd6:    note_addr_reg = 5'd6;   // L7
            5'd7:    note_addr_reg = 5'd7;   // M1
            5'd8:    note_addr_reg = 5'd8;   // M2
            5'd9:    note_addr_reg = 5'd9;   // M3
            5'd10:   note_addr_reg = 5'd10;  // M4
            5'd11:   note_addr_reg = 5'd11;  // M5
            5'd12:   note_addr_reg = 5'd12;  // M6
            5'd13:   note_addr_reg = 5'd13;  // M7
            5'd14:   note_addr_reg = 5'd14;  // H1
            5'd15:   note_addr_reg = 5'd15;  // H2
            default: note_addr_reg = 5'd0;
        endcase
    end
 
    assign note_addr  = note_addr_reg;
    assign note_valid = key_valid;
 
endmodule
