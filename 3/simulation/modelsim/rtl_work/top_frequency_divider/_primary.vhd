library verilog;
use verilog.vl_types.all;
entity top_frequency_divider is
    port(
        clk_50mhz       : in     vl_logic;
        rst             : in     vl_logic;
        clr_n           : in     vl_logic;
        ld_n            : in     vl_logic;
        enp             : in     vl_logic;
        ent             : in     vl_logic;
        data            : in     vl_logic_vector(3 downto 0);
        en              : in     vl_logic;
        count_out       : out    vl_logic_vector(3 downto 0);
        rco             : out    vl_logic;
        a               : out    vl_logic;
        b               : out    vl_logic;
        c               : out    vl_logic;
        d               : out    vl_logic;
        e               : out    vl_logic;
        f               : out    vl_logic;
        g               : out    vl_logic;
        sel             : out    vl_logic;
        led_10hz        : out    vl_logic;
        led_100hz       : out    vl_logic;
        led_1khz        : out    vl_logic
    );
end top_frequency_divider;
