module frequency_counter (
    input        clk,
    input        rst_n,
    input [16:0] div_factor,
    input        en,
    output reg   f_out
);

    reg [16:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 17'h0;
            f_out <= 1'b0;
        end
        else if (!en) begin
            // 禁止时保持输出
            f_out <= 1'b0;
        end
        else if (counter == 17'h0) begin
            // 计数器减到0，翻转输出并重新加载
            counter <= div_factor - 1'b1;
            f_out <= ~f_out;
        end
        else begin
            // 正常计数递减
            counter <= counter - 1'b1;
        end
    end

endmodule
