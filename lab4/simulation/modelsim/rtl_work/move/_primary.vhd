library verilog;
use verilog.vl_types.all;
entity move is
    port(
        sys_clk         : in     vl_logic;
        en              : in     vl_logic;
        data1           : in     vl_logic_vector(3 downto 0);
        data2           : in     vl_logic_vector(3 downto 0);
        ds1             : out    vl_logic;
        ds2             : out    vl_logic;
        ds3             : out    vl_logic;
        ds4             : out    vl_logic;
        ds5             : out    vl_logic;
        ds6             : out    vl_logic;
        ds7             : out    vl_logic;
        ds8             : out    vl_logic;
        a               : out    vl_logic;
        b               : out    vl_logic;
        c               : out    vl_logic;
        d               : out    vl_logic;
        e               : out    vl_logic;
        f               : out    vl_logic;
        g               : out    vl_logic
    );
end move;
