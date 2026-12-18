library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mips_tb is
end mips_tb;

architecture sim of mips_tb is
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal instr     : std_logic_vector(31 downto 0) := x"00000000";
    signal readdata  : std_logic_vector(31 downto 0) := x"00000000";
    signal pc        : std_logic_vector(31 downto 0);
    signal memwrite  : std_logic;
    signal aluout    : std_logic_vector(31 downto 0);
    signal writedata : std_logic_vector(31 downto 0);
    signal done      : boolean := false;
begin

    -- 10 ns clock, stops when the test is done
    clk <= not clk after 5 ns when not done else '0';

    uut : entity work.mips
        port map (clk => clk, reset => reset, instr => instr, readdata => readdata,
                  pc => pc, memwrite => memwrite, aluout => aluout, writedata => writedata);

    -- there is no instruction memory here, so we give one instruction per clock
    process
    begin
        wait for 10 ns;
        reset <= '0';

        instr <= x"20020005";   -- addi $2,$0,5
        wait for 10 ns;
        assert aluout = x"00000005" report "addi $2 failed" severity error;

        instr <= x"2003000C";   -- addi $3,$0,12
        wait for 10 ns;
        assert aluout = x"0000000C" report "addi $3 failed" severity error;

        instr <= x"00432020";   -- add $4,$2,$3   (5 + 12 = 17 = 0x11)
        wait for 10 ns;
        assert aluout = x"00000011" report "add failed" severity error;

        instr <= x"00622822";   -- sub $5,$3,$2   (12 - 5 = 7)
        wait for 10 ns;
        assert aluout = x"00000007" report "sub failed" severity error;

        instr <= x"AC040050";   -- sw $4,80($0)
        wait for 10 ns;
        assert memwrite = '1' and aluout = x"00000050" and writedata = x"00000011"
            report "sw failed" severity error;

        instr <= x"8C060050";   -- lw $6,80($0)   (memory answers 0x11)
        readdata <= x"00000011";
        wait for 10 ns;
        assert memwrite = '0' and aluout = x"00000050" report "lw failed" severity error;

        instr <= x"AC060054";   -- sw $6,84($0)   (shows that lw loaded $6)
        wait for 10 ns;
        assert writedata = x"00000011" report "lw did not load $6" severity error;

        instr <= x"10860001";   -- beq $4,$6,+1   (equal, so the branch is taken)
        wait for 10 ns;
        assert pc = x"00000024" report "beq failed" severity error;

        instr <= x"08000011";   -- j 0x11         (jump to address 0x44)
        wait for 10 ns;
        assert pc = x"00000044" report "jump failed" severity error;

        report "MIPS test finished";
        done <= true;
        wait;
    end process;

end sim;
