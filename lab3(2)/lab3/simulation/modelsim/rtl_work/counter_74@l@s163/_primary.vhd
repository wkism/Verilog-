library verilog;
use verilog.vl_types.all;
entity counter_74LS163 is
    port(
        clk             : in     vl_logic;
        clr_n           : in     vl_logic;
        ld_n            : in     vl_logic;
        enp             : in     vl_logic;
        ent             : in     vl_logic;
        data            : in     vl_logic_vector(3 downto 0);
        q               : out    vl_logic_vector(3 downto 0);
        rco             : out    vl_logic
    );
end counter_74LS163;
