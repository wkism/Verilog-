module fan_1015 (
	input  [9:0] in_xkn,
    output [9:0] out_xkn
	);
    
    assign out_xkn = ~in_xkn;
	
endmodule