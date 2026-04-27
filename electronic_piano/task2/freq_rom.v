module freq_rom (
    input  [4:0]  addr,
    input         flag,
    output reg [16:0] data
);

    // 纯组合逻辑实现，兼容 Quartus 综合
    // 分频因子数据严格来自文档表2
    // 计算方法：(50MHz / 目标频率) / 2
    always @(*) begin
        if (!flag)
            data = 17'h00000;
        else begin
            case (addr)
                5'd0:    data = 17'h1754E;  // L1  261.6Hz  计数值95566
                5'd1:    data = 17'h14C81;  // L2  293.7Hz  计数值85121
                5'd2:    data = 17'h1284A;  // L3  329.6Hz  计数值75850
                5'd3:    data = 17'h117A8;  // L4  349.2Hz  计数值71592
                5'd4:    data = 17'h0F920;  // L5  392Hz    计数值63776
                5'd5:    data = 17'h0DDF2;  // L6  440Hz    计数值56818
                5'd6:    data = 17'h0C5BA;  // L7  493.9Hz  计数值50618
                5'd7:    data = 17'h0BA9E;  // M1  523.3Hz  计数值47774
                5'd8:    data = 17'h0A648;  // M2  587.3Hz  计数值42568
                5'd9:    data = 17'h0941F;  // M3  659.3Hz  计数值37919
                5'd10:   data = 17'h08BCF;  // M4  698.5Hz  计数值35791
                5'd11:   data = 17'h07C90;  // M5  784Hz    计数值31888
                5'd12:   data = 17'h06EF9;  // M6  880Hz    计数值28409
                5'd13:   data = 17'h062DD;  // M7  987.8Hz  计数值25309
                5'd14:   data = 17'h05D68;  // H1  1045.5Hz 计数值23912
                5'd15:   data = 17'h05322;  // H2  1174.7Hz 计数值21282
                5'd16:   data = 17'h04A11;  // H3  1318.5Hz 计数值18961
                5'd17:   data = 17'h045E9;  // H4  1396.9Hz 计数值17897
                5'd18:   data = 17'h03E48;  // H5  1568Hz   计数值15944
                5'd19:   data = 17'h0377D;  // H6  1760Hz   计数值14205
                5'd20:   data = 17'h0316F;  // H7  1975.5Hz 计数值12655
                default: data = 17'h00000;
            endcase
        end
    end

endmodule
