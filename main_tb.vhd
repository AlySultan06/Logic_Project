library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use std.env.all;

entity main_tb is
end main_tb;

architecture sim of main_tb is
  constant CLK_PERIOD : time := 10 ns;

  signal clk         : std_logic := '0';
  signal rst         : std_logic := '0';
  signal writedata   : std_logic_vector(31 downto 0);
  signal dataadr     : std_logic_vector(31 downto 0);
  signal memwrite    : std_logic;
  signal stores_seen : integer := 0;
begin
  clk <= not clk after CLK_PERIOD / 2;
  dut : entity work.Main_module
    port map (
      CLK       => clk,
      RST       => rst,
      Writedata => writedata,
      dataadr   => dataadr,
      memwrite  => memwrite
    );

  check_writes : process (clk)
  begin
    if rising_edge(clk) and rst = '0' and memwrite = '1' then
      if stores_seen = 0 then
        assert dataadr = x"00000050" and writedata = x"00000007"
          report "Unexpected first store" severity failure;
      elsif stores_seen = 1 then
        assert dataadr = x"00000054" and writedata = x"00000007"
          report "Unexpected second store" severity failure;
      else
        assert false report "Unexpected extra store" severity failure;
      end if;

      stores_seen <= stores_seen + 1;
    end if;
  end process;

  stimulus : process
  begin
    rst <= '1';
    wait for 2 * CLK_PERIOD;
    rst <= '0';

    wait for 25 * CLK_PERIOD;
    assert stores_seen = 2
      report "Expected two memory writes" severity failure;

    report "CPU test passed" severity note;
    stop;
    wait;
  end process;
end sim;


