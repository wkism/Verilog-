module seg_led_static_1015 (
	 input               clk_xkn     ,   // 时钟信号
    input               rst_n_xkn   ,   // 复位信号（低有效）
    input        [2:0]  num_xkn     ,
    output  reg  [5:0]  sel_xkn     ,   // 数码管位选
    output  reg  [6:0]  seg_led_xkn     // 数码管段选
);
//*****************************************************
//**                    main code
//*****************************************************

//控制数码管位选信号（低电平有效），选中所有的数码管
always @ (posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn)
        sel_xkn <= 6'b111111;
    else
        sel_xkn <= 6'b011111;
end

//根据数码管显示的数值，控制段选信号
always @ (posedge clk_xkn or negedge rst_n_xkn) begin
    if (!rst_n_xkn)
        seg_led_xkn <= 7'b1000000;
    else begin
        case (num_xkn)
            4'h0 :    seg_led_xkn <= 7'b0111111;
            4'h1 :    seg_led_xkn <= 7'b0000110;
            4'h2 :    seg_led_xkn <= 7'b1011011;
            4'h3 :    seg_led_xkn <= 7'b1001111;
            4'h4 :    seg_led_xkn <= 7'b1100110;
            4'h5 :    seg_led_xkn <= 7'b1101101;
            4'h6 :    seg_led_xkn <= 7'b1111101;
            4'h7 :    seg_led_xkn <= 7'b0000111;
            4'h8 :    seg_led_xkn <= 7'b1111111;
            4'h9 :    seg_led_xkn <= 7'b1101111;
            4'ha :    seg_led_xkn <= 7'b1110111;
            4'hb :    seg_led_xkn <= 7'b1111100;
            4'hc :    seg_led_xkn <= 7'b0111001;
            4'hd :    seg_led_xkn <= 7'b1011110;
            4'he :    seg_led_xkn <= 7'b1111001;
            4'hf :    seg_led_xkn <= 7'b1110001;
            default : seg_led_xkn <= 7'b0111111;
        endcase
    end
end

endmodule 