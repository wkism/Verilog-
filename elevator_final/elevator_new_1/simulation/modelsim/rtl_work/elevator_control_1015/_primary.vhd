library verilog;
use verilog.vl_types.all;
entity elevator_control_1015 is
    port(
        sys_clk_yy      : in     vl_logic;
        sys_rst_n_yy    : in     vl_logic;
        keycode_yy      : in     vl_logic_vector(4 downto 0);
        key_ready_yy    : in     vl_logic;
        floor_up_indicator_yy: out    vl_logic_vector(2 downto 0);
        floor_down_indicator_yy: out    vl_logic_vector(3 downto 1);
        internal_request_yy: out    vl_logic_vector(3 downto 0);
        moving_up_yy    : out    vl_logic;
        moving_down_yy  : out    vl_logic;
        floor_display_yy: out    vl_logic_vector(2 downto 0);
        door_open_indicator_yy: out    vl_logic
    );
end elevator_control_1015;
