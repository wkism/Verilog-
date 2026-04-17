module led(sys_clk, rst_n, mode_sel, row, col);
    input sys_clk, rst_n;
    input mode_sel;                
    output [15:0] row;
    output [3:0] col;
    
    wire clk_scan;                 
    wire clk_1hz;                  
    
 //25000 
    frequency_divider #(.N(2)) fd_scan(
        .sys_clk(sys_clk),
        .rst_n(rst_n),
        .clk_out(clk_scan)
    );
    
    // 25000000
    frequency_divider #(.N(5)) fd_1hz(
        .sys_clk(sys_clk),
        .rst_n(rst_n),
        .clk_out(clk_1hz)
    );
    
	 display1 u_display(
        .clk(clk_scan),
        .rst_n(rst_n),
        .switch_pulse(clk_1hz),    
        .mode_sel(mode_sel),       
        .row(row),
        .col(col)
    );
endmodule