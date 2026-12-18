library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity main_tb is
end main_tb;

architecture sim of main_tb is
    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal writedata : std_logic_vector(31 downto 0);
    signal dataadr   : std_logic_vector(31 downto 0);
    signal memwrite  : std_logic;
    signal done      : boolean := false;
begin

    -- 10 ns clock, stops when the test is done
    clk <= not clk after 5 ns when not done else '0';

    uut : entity work.Main_module
        port map (CLK => clk, RST => rst, Writedata => writedata,
                  dataadr => dataadr, memwrite => memwrite);

    -- the program is already inside program_memory, so we only reset and watch
    process
    begin
        wait for 20 ns;
        rst <= '0';

        -- first store: 7 to address 80 (0x50)
        wait until rising_edge(clk) and memwrite = '1' for 300 ns;
        assert memwrite = '1' and dataadr = x"00000050" and writedata = x"00000007"
            report "first store is wrong" severity failure;

        -- second store: 7 to address 84 (0x54)
        wait until rising_edge(clk) and memwrite = '1' for 300 ns;
        assert memwrite = '1' and dataadr = x"00000054" and writedata = x"00000007"
            report "second store is wrong" severity failure;

        -- there must be no more stores
        wait until rising_edge(clk) and memwrite = '1' for 80 ns;
        assert memwrite = '0' report "unexpected extra store" severity failure;

        report "CPU test passed";
        done <= true;
        wait;
    end process;

end sim;
