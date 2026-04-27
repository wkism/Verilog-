module key_encoder (
    input  [4:0] key_code,
    input        key_valid,
    output [4:0] note_addr,
    output       note_valid
);

    // 4x4键盘到21个音符的映射
    // 按键布局：
    // [0]  [1]  [2]  [3]      低音1 低音2 低音3 低音4
    // [4]  [5]  [6]  [7]  →   低音5 低音6 低音7 中音1
    // [8]  [9] [10] [11]      中音2 中音3 中音4 中音5
    // [12][13][14][15]        中音6 中音7 高音1 高音2

    reg [4:0] note_addr_reg;

    always @(*) begin
        case (key_code)
            5'd0:  note_addr_reg = 5'd0;   // 低音1 (65.41Hz)
            5'd1:  note_addr_reg = 5'd1;   // 低音2 (73.42Hz)
            5'd2:  note_addr_reg = 5'd2;   // 低音3 (82.41Hz)
            5'd3:  note_addr_reg = 5'd3;   // 低音4 (87.31Hz)
            5'd4:  note_addr_reg = 5'd4;   // 低音5 (98.00Hz)
            5'd5:  note_addr_reg = 5'd5;   // 低音6 (110.00Hz)
            5'd6:  note_addr_reg = 5'd6;   // 低音7 (123.47Hz)
            5'd7:  note_addr_reg = 5'd7;   // 中音1 (130.81Hz)
            5'd8:  note_addr_reg = 5'd8;   // 中音2 (146.83Hz)
            5'd9:  note_addr_reg = 5'd9;   // 中音3 (164.81Hz)
            5'd10: note_addr_reg = 5'd10;  // 中音4 (174.61Hz)
            5'd11: note_addr_reg = 5'd11;  // 中音5 (196.00Hz)
            5'd12: note_addr_reg = 5'd12;  // 中音6 (220.00Hz)
            5'd13: note_addr_reg = 5'd13;  // 中音7 (246.94Hz)
            5'd14: note_addr_reg = 5'd14;  // 高音1 (261.63Hz)
            5'd15: note_addr_reg = 5'd15;  // 高音2 (293.66Hz)
            default: note_addr_reg = 5'd0;
        endcase
    end

    assign note_addr = note_addr_reg;
    assign note_valid = key_valid;

endmodule
