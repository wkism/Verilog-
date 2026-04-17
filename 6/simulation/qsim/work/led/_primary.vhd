library verilog;
use verilog.vl_types.all;
entity led is
    port(
        sys_clk         : in     vl_logic;
        rst_n           : in     vl_logic;
        mode_sel        : in     vl_logic;
        row             : out    vl_logic_vector(15 downto 0);
        col             : out    vl_logic_vector(3 downto 0)
    );
end led;
