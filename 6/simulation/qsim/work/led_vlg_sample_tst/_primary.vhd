library verilog;
use verilog.vl_types.all;
entity led_vlg_sample_tst is
    port(
        mode_sel        : in     vl_logic;
        rst_n           : in     vl_logic;
        sys_clk         : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end led_vlg_sample_tst;
