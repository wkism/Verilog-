library verilog;
use verilog.vl_types.all;
entity frequency_divider is
    generic(
        N               : integer := 10
    );
    port(
        clk_50mhz       : in     vl_logic;
        rst             : in     vl_logic;
        clk_out         : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of N : constant is 1;
end frequency_divider;
