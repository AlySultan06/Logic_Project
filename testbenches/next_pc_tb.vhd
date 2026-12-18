library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity next_pc_tb is
end next_pc_tb;

architecture sim of next_pc_tb is
    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';
    signal jump       : std_logic := '0';
    signal branch     : std_logic := '0';
    signal zero       : std_logic := '0';
    signal instr_25_0 : std_logic_vector(25 downto 0) := (others => '0');
    signal sign_ext   : std_logic_vector(31 downto 0) := x"00000000";
    signal pc_out     : std_logic_vector(31 downto 0);
    signal done       : boolean := false;
begin

    -- 10 ns clock, stops when the test is done
    clk <= not clk after 5 ns when not done else '0';

    uut : entity work.next_pc
        port map (clk => clk, reset => reset, jump => jump, branch => branch, zero => zero,
                  instr_25_0 => instr_25_0, sign_ext => sign_ext, pc_out => pc_out);

    process
    begin
        wait for 10 ns;
        assert pc_out = x"00000000" report "reset failed" severity error;
        reset <= '0';

        wait for 10 ns;         -- normal: PC + 4
        assert pc_out = x"00000004" report "PC+4 failed" severity error;

        branch <= '1';          -- branch taken: 4 + 4 + (3 x 4) = 0x14
        zero <= '1';
        sign_ext <= x"00000003";
        wait for 10 ns;
        assert pc_out = x"00000014" report "branch taken failed" severity error;

        zero <= '0';            -- branch not taken: PC + 4
        wait for 10 ns;
        assert pc_out = x"00000018" report "branch not taken failed" severity error;

        branch <= '0';          -- jump to word 0x11 = address 0x44
        jump <= '1';
        instr_25_0 <= "00000000000000000000010001";
        wait for 10 ns;
        assert pc_out = x"00000044" report "jump failed" severity error;

        jump <= '0';            -- reset returns the PC to 0
        reset <= '1';
        wait for 10 ns;
        assert pc_out = x"00000000" report "second reset failed" severity error;

        report "next_pc test finished";
        done <= true;
        wait;
    end process;

end sim;
