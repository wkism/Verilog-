library verilog;
use verilog.vl_types.all;
entity led_vlg_check_tst is
    port(
        col             : in     vl_logic_vector(3 downto 0);
        row             : in     vl_logic_vector(15 downto 0);
        sampler_rx      : in     vl_logic
    );
end led_vlg_check_tst;
