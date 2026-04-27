// ============================================================
// frequency_counter.v  —  最终修正版（边界同步切换频率）
//
// 修复了两个导致音质差的根本原因：
//
// ① 原来（音质差的根本原因）：
//    div_factor 一旦变化立刻生效，counter 在中途被强制截断
//
//    例：从低音1(div=95566)换到中音5(div=31888)
//        counter 数到 60000 时 div 突变
//        → 60000 >= 31887 成立，立即翻转
//        → 这个半周期只有 60000 个 tick（本应 95566）
//        → 波形断裂，咔哒声，断续感
//
// ② 修正（边界同步）：
//    div_factor 变化存入 next_div，等当前半周期走完才切换
//
//    例：counter 数到 95566 完成这半拍 → 此时切换到 31888
//        → 下一个半拍完整地计 31888
//        → 波形无截断，切键无咔哒，连贯自然
//
//   时序示意图：
//   div_factor:  ─── 95566 ─────────────────╮╭─ 31888 ────
//   counter:      0→→→→→→→→→→→95566│0→→→31888│0→→→→
//   f_internal:   ─────────────────────┐     └─────────┐
//                                      └───────         └───
//                                      ↑边界切换，完整无截断
//
// ③ 输出门控（上版已有，保留）：
//    en=0 时立即静音，但内部计数不受影响（换键不产生pop声）
// ============================================================
module frequency_counter (
    input            clk,
    input            rst_n,
    input  [16:0]    div_factor,  // 来自 freq_rom，可能随时变化
    input            en,          // 来自 note_valid
    output           f_out        // 音频方波输出
);

    reg [16:0] counter;
    reg        f_internal;
    reg [16:0] div_latch;   // 当前正在使用的分频因子（边界同步更新）

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter    <= 17'd0;
            f_internal <= 1'b0;
            div_latch  <= 17'd0;
        end

        // ─── 情况1：当前没有有效因子（无按键或复位后）───
        else if (div_latch == 17'd0) begin
            f_internal <= 1'b0;
            counter    <= 17'd0;
            // 只要 div_factor 变为有效值，立即加载（因为此时没有进行中的半周期）
            if (div_factor != 17'd0)
                div_latch <= div_factor;
        end

        // ─── 情况2：当前半周期计数到头（边界！）───
        else if (counter >= div_latch - 17'd1) begin
            counter    <= 17'd0;
            f_internal <= ~f_internal;
            // ★ 关键：在且仅在边界处更新 div_latch
            // 无论 div_factor 在中途改变了多少次，
            // 都在这里统一采样最新值，当前半周期完全不受影响
            div_latch  <= div_factor;
        end

        // ─── 情况3：正常递增计数 ───
        else begin
            counter <= counter + 17'd1;
        end
    end

    // 输出门控：en=0 立即静音，内部计数继续
    // 这样松键不会有 pop 声，再次按键也能从干净状态发声
    assign f_out = en ? f_internal : 1'b0;

endmodule