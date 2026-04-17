// ============================================================
// 模块名：bcd_to_7seg
// 功能：将4位BCD码转换为7段数码管编码
// 段定义（共阳极，低电平点亮）：
//   seg[7:0] = {dp, g, f, e, d, c, b, a}
//   
//        a
//      -----
//     |     |
//   f |     | b
//     |  g  |
//      -----
//     |     |
//   e |     | c
//     |     |
//      -----
//        d      dp
// ============================================================
module bcd_to_7seg (
    input  wire [3:0] bcd,
    input  wire       dp,     // 小数点
    output reg  [7:0] seg
);

    always @(*) begin
        case (bcd)
            // 数字0-9的七段码编码（共阳极，低电平有效）
            //           dp  g  f  e  d  c  b  a
            4'h0: seg = {~dp, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};  // 0: abcdef
            4'h1: seg = {~dp, 1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1};  // 1: bc
            4'h2: seg = {~dp, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0};  // 2: abdeg
            4'h3: seg = {~dp, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};  // 3: abcdg
            4'h4: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b1};  // 4: bcfg
            4'h5: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0};  // 5: acdfg
            4'h6: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b0};  // 6: acdefg
            4'h7: seg = {~dp, 1'b1, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0};  // 7: abc
            4'h8: seg = {~dp, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};  // 8: abcdefg
            4'h9: seg = {~dp, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0};  // 9: abcdfg
            // 特殊字符
            4'hA: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0};  // A: abcefg
            4'hB: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b1};  // b: cdefg
            4'hC: seg = {~dp, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b0};  // C: adef
            4'hD: seg = {~dp, 1'b0, 1'b1, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1};  // d: bcdeg
            4'hE: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1, 1'b0};  // E: adefg
            4'hF: seg = {~dp, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0};  // F: aefg
            default: seg = {~dp, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1}; // 全灭
        endcase
    end

endmodule
