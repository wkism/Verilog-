module freq_rom (
    input  [4:0] addr,
    input        flag,
    output [16:0] data
);

    reg [16:0] rom [0:20];

    initial begin
        // 分频因子表（17位）
        // 计算方法：(50MHz / 目标频率) / 2
        rom[0]  = 17'h1754E;  // 低音1  (261.6Hz)
        rom[1]  = 17'h14C81;  // 低音2  (293.7Hz)
        rom[2]  = 17'h1284A;  // 低音3  (329.6Hz)
        rom[3]  = 17'h117A8;  // 低音4  (349.2Hz)
        rom[4]  = 17'h0F920;  // 低音5  (392Hz)
        rom[5]  = 17'h0DDF2;  // 低音6  (440Hz)
        rom[6]  = 17'h0C5BA;  // 低音7  (493.9Hz)
        rom[7]  = 17'h0BA9E;  // 中音1  (523.3Hz)
        rom[8]  = 17'h0A648;  // 中音2  (587.3Hz)
        rom[9]  = 17'h0941F;  // 中音3  (659.3Hz)
        rom[10] = 17'h08BCF;  // 中音4  (698.5Hz)
        rom[11] = 17'h07C90;  // 中音5  (784Hz)
        rom[12] = 17'h06EF9;  // 中音6  (880Hz)
        rom[13] = 17'h062DD;  // 中音7  (987.8Hz)
        rom[14] = 17'h05322;  // 高音1  (1174.7Hz)
        rom[15] = 17'h04A11;  // 高音2  (1318.5Hz)
        rom[16] = 17'h045E9;  // 高音3  (1396.9Hz)
        rom[17] = 17'h03E48;  // 高音4  (1568Hz)
        rom[18] = 17'h0377D;  // 高音5  (1760Hz)
        rom[19] = 17'h037FC;  // 高音6  (1975.5Hz)
        rom[20] = 17'h0316F;  // 高音7  (NaNHz)
    end

    assign data = flag ? rom[addr] : 17'h0;

endmodule
