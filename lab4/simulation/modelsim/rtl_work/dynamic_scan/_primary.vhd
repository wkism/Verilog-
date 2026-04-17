library verilog;
use verilog.vl_types.all;
entity dynamic_scan is
    port(
        clk             : in     vl_logic;
        sel             : out    vl_logic_vector(2 downto 0);
        ds1             : out    vl_logic;
        ds2             : out    vl_logic;
        ds3             : out    vl_logic;
        ds4             : out    vl_logic;
        ds5             : out    vl_logic;
        ds6             : out    vl_logic;
        ds7             : out    vl_logic;
        ds8             : out    vl_logic
    );
end dynamic_scan;
