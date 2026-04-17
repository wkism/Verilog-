library verilog;
use verilog.vl_types.all;
entity choose8_1 is
    port(
        en              : in     vl_logic;
        sel             : in     vl_logic_vector(2 downto 0);
        data1           : in     vl_logic_vector(3 downto 0);
        data2           : in     vl_logic_vector(3 downto 0);
        data            : out    vl_logic_vector(3 downto 0)
    );
end choose8_1;
