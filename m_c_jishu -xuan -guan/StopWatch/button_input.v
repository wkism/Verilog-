module button_input (
           clk,
           mode_key,
           split_reset_key,
           start_stop_key,
           recall_key,
           mode,
           split_reset,
           start_stop,
           recall,
           rst_n
       );
input clk, mode_key, split_reset_key, start_stop_key, recall_key,rst_n;
output mode, split_reset, start_stop, recall;

  button_Debounce u1 (
      .clk(clk),
	  .rst_n(rst_n),
      .sw_in(mode_key),
      .sw_out(mode)
  );
button_Debounce u2 (
                    .clk(clk),
                    .rst_n(rst_n),
                    .sw_in(split_reset_key),
                    .sw_out(split_reset)
                );
button_Debounce u3 (
                    .clk(clk),
                    .rst_n(rst_n),
                    .sw_in(start_stop_key),
                    .sw_out(start_stop)
                );
button_Debounce u4 (
                    .clk(clk),
                    .rst_n(rst_n),
                    .sw_in(recall_key),
                    .sw_out(recall)
                );
endmodule