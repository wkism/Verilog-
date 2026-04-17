module lamp(
    input sys_clk,
    input reset,
    output [7:0] out
);

wire clk;

frequency_divider fd(
    .sys_clk(sys_clk),
    .clk_out(clk)  
);

eight_state_machine esm(
    .clk(clk),
    .reset(reset),
    .out(out)
);

endmodule