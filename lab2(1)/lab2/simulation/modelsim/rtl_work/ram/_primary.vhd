library verilog;
use verilog.vl_types.all;
entity ram is
    port(
        write           : in     vl_logic_vector(3 downto 0);
        addr            : in     vl_logic_vector(2 downto 0);
        en              : in     vl_logic;
        data            : out    vl_logic_vector(3 downto 0)
    );
end ram;
