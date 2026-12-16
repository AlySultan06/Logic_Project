library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Data memory: RAM of 64 words.
-- Synchronous write (rising edge, when we = '1'), asynchronous read.
-- 'a' is a byte address, so the word index is a(7 downto 2).
entity data_memory is
    port ( clk : in  STD_LOGIC;
           we  : in  STD_LOGIC;
           a   : in  STD_LOGIC_VECTOR(31 downto 0);
           wd  : in  STD_LOGIC_VECTOR(31 downto 0);
           rd  : out STD_LOGIC_VECTOR(31 downto 0) );
end data_memory;

architecture behavioral of data_memory is
    type ram_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal ram : ram_type := (others => (others => '0'));
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                ram(to_integer(unsigned(a(7 downto 2)))) <= wd;
            end if;
        end if;
    end process;

    rd <= ram(to_integer(unsigned(a(7 downto 2))));
end behavioral;
