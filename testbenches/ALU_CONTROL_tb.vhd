library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity alu_control_tb is
end alu_control_tb;

architecture sim of alu_control_tb is
    signal alu_op  : std_logic_vector(1 downto 0) := "00";
    signal funct   : std_logic_vector(5 downto 0) := "000000";
    signal alu_ctl : std_logic_vector(3 downto 0);
begin

    -- ALU control is combinational, so it has no clock or reset
    uut : entity work.ALUControl
        port map (alu_op => alu_op, funct => funct, alu_ctl => alu_ctl);

    process
    begin
        -- lw / sw / addi : always ADD
        alu_op <= "00";
        wait for 10 ns;
        assert alu_ctl = "0010" report "lw/sw failed" severity error;

        -- beq : always SUB
        alu_op <= "01";
        wait for 10 ns;
        assert alu_ctl = "0110" report "beq failed" severity error;

        -- R-type : the funct field chooses the operation
        alu_op <= "10";

        funct <= "100000";  -- add
        wait for 10 ns;
        assert alu_ctl = "0010" report "add failed" severity error;

        funct <= "100010";  -- sub
        wait for 10 ns;
        assert alu_ctl = "0110" report "sub failed" severity error;

        funct <= "100100";  -- and
        wait for 10 ns;
        assert alu_ctl = "0000" report "and failed" severity error;

        funct <= "100101";  -- or
        wait for 10 ns;
        assert alu_ctl = "0001" report "or failed" severity error;

        funct <= "101010";  -- slt
        wait for 10 ns;
        assert alu_ctl = "0111" report "slt failed" severity error;

        funct <= "100111";  -- nor
        wait for 10 ns;
        assert alu_ctl = "1100" report "nor failed" severity error;

        report "ALU control test finished";
        wait;
    end process;

end sim;
