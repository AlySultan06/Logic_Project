library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_tb is
end control_tb;

architecture sim of control_tb is
    signal opcode   : std_logic_vector(5 downto 0) := "000000";
    signal regdst   : std_logic;
    signal regwrite : std_logic;
    signal alusrc   : std_logic;
    signal memtoreg : std_logic;
    signal memread  : std_logic;
    signal memwrite : std_logic;
    signal aluop    : std_logic_vector(1 downto 0);
    signal branch   : std_logic;
    signal jump     : std_logic;

    -- all outputs side by side, so each instruction needs only one check
    signal outputs  : std_logic_vector(9 downto 0);
begin

    -- the control unit is combinational, so it has no clock or reset
    uut : entity work.control
        port map (opcode => opcode, regdst => regdst, regwrite => regwrite,
                  alusrc => alusrc, memtoreg => memtoreg, memread => memread,
                  memwrite => memwrite, aluop => aluop, branch => branch, jump => jump);

    outputs <= regdst & regwrite & alusrc & memtoreg & memread & memwrite & aluop & branch & jump;

    -- order of bits: regdst regwrite alusrc memtoreg memread memwrite aluop(2) branch jump
    process
    begin
        opcode <= "000000";     -- R-type
        wait for 10 ns;
        assert outputs = "1100001000" report "R-type failed" severity error;

        opcode <= "100011";     -- lw
        wait for 10 ns;
        assert outputs = "0111100000" report "lw failed" severity error;

        opcode <= "101011";     -- sw
        wait for 10 ns;
        assert outputs = "0010010000" report "sw failed" severity error;

        opcode <= "000100";     -- beq
        wait for 10 ns;
        assert outputs = "0000000110" report "beq failed" severity error;

        opcode <= "000010";     -- j
        wait for 10 ns;
        assert outputs = "0000000001" report "j failed" severity error;

        opcode <= "001000";     -- addi
        wait for 10 ns;
        assert outputs = "0110000000" report "addi failed" severity error;

        opcode <= "111111";     -- unknown opcode: everything off
        wait for 10 ns;
        assert outputs = "0000000000" report "unknown opcode failed" severity error;

        report "Control test finished";
        wait;
    end process;

end sim;
