library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath_tb is
end datapath_tb;

architecture sim of datapath_tb is
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal instr     : std_logic_vector(31 downto 0) := x"00000000";
    signal readdata  : std_logic_vector(31 downto 0) := x"00000000";
    signal regdst    : std_logic := '0';
    signal jump      : std_logic := '0';
    signal branch    : std_logic := '0';
    signal memtoreg  : std_logic := '0';
    signal aluop     : std_logic_vector(3 downto 0) := "0010";
    signal alusrc    : std_logic := '0';
    signal regwrite  : std_logic := '0';
    signal zero      : std_logic;
    signal pc        : std_logic_vector(31 downto 0);
    signal aluout    : std_logic_vector(31 downto 0);
    signal writedata : std_logic_vector(31 downto 0);
    signal done      : boolean := false;
begin

    -- 10 ns clock, stops when the test is done
    clk <= not clk after 5 ns when not done else '0';

    uut : entity work.datapath
        port map (clk => clk, reset => reset, instr => instr, readdata => readdata,
                  regdst => regdst, jump => jump, branch => branch, memtoreg => memtoreg,
                  aluop => aluop, alusrc => alusrc, regwrite => regwrite, zero => zero,
                  pc => pc, aluout => aluout, writedata => writedata);

    -- there is no control unit here, so we set the control signals by hand
    process
    begin
        wait for 10 ns;
        reset <= '0';

        instr <= x"20020005";   -- addi $2,$0,5
        alusrc <= '1';
        regwrite <= '1';
        wait for 10 ns;
        assert aluout = x"00000005" report "addi $2 failed" severity error;

        instr <= x"2003000C";   -- addi $3,$0,12
        wait for 10 ns;
        assert aluout = x"0000000C" report "addi $3 failed" severity error;

        instr <= x"00432020";   -- add $4,$2,$3
        regdst <= '1';
        alusrc <= '0';
        wait for 10 ns;
        assert aluout = x"00000011" report "add failed" severity error;

        instr <= x"AC040050";   -- sw $4,80($0)
        regdst <= '0';
        alusrc <= '1';
        regwrite <= '0';
        wait for 10 ns;
        assert aluout = x"00000050" and writedata = x"00000011" report "sw failed" severity error;

        instr <= x"8C050050";   -- lw $5,80($0)   (memory answers 0x11)
        readdata <= x"00000011";
        memtoreg <= '1';
        regwrite <= '1';
        wait for 10 ns;
        assert aluout = x"00000050" report "lw failed" severity error;

        instr <= x"10850001";   -- beq $4,$5,+1   (equal, so the branch is taken)
        memtoreg <= '0';
        regwrite <= '0';
        alusrc <= '0';
        aluop <= "0110";
        branch <= '1';
        wait for 10 ns;
        assert zero = '1' and pc = x"0000001C" report "beq failed" severity error;

        instr <= x"08000011";   -- j 0x11
        branch <= '0';
        jump <= '1';
        wait for 10 ns;
        assert pc = x"00000044" report "jump failed" severity error;

        report "Datapath test finished";
        done <= true;
        wait;
    end process;

end sim;
