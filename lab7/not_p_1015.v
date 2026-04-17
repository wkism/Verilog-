module not_p_1015 #(parameter n = 10)(
	input  [n-1:0] in_yy,
    output [n-1:0] out_yy
	);
    
    assign out_yy = ~in_yy;
	
endmodule