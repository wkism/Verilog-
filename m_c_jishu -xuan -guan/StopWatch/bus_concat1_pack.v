module bus_concat1_pack(in1,in2,in3,in4,in5,in6,in7,in8,out);

  //Ports
  input [3:0] in1,in2,in3,in4,in5,in6,in7,in8;
  output [31:0] out;

  bus_concat1  bus_concat1_inst (
    .in1(in1),
    .in2(in2),
    .in3(in3),
    .in4(in4),
    .in5(in5),
    .in6(in6),
    .in7(in7),
    .in8(in8),
    .out(out)
  );

endmodule