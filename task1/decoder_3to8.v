module decoder_3to8 (
    input  [2:0] sw,      // 三位开关输入
    input        en,      // 使能信号（高电平有效）
    output [7:0] led      // 八位LED输出（低电平有效）
);
// 组合逻辑：译码
    assign led = en ? ~(8'b1 << sw) : 8'b1111_1111;
    
    // 解释：
    // en=1时：8'b1 << sw 产生对应位置为1，其余为0的8位值，然后取反得到低电平有效
    // en=0时：所有LED都熄灭（输出全1）

endmodule