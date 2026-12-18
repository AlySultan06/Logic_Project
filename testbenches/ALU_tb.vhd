library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_tb is
end ALU_tb;

architecture sim of ALU_tb is
    signal data1   : std_logic_vector(31 downto 0) := x"00000000";
    signal data2   : std_logic_vector(31 downto 0) := x"00000000";
    signal aluop   : std_logic_vector(3 downto 0)  := "0000";
    signal dataout : std_logic_vector(31 downto 0);
    signal zflag   : std_logic;
begin

    -- the ALU is combinational, so it has no clock or reset
    uut : entity work.ALU
        port map (data1 => data1, data2 => data2, aluop => aluop,
                  dataout => dataout, zflag => zflag);

    process
    begin
        data1 <= x"0000000C";   -- 12
        data2 <= x"00000005";   -- 5

        aluop <= "0000";        -- AND
        wait for 10 ns;
        assert dataout = x"00000004" report "AND failed" severity error;

        aluop <= "0001";        -- OR
        wait for 10 ns;
        assert dataout = x"0000000D" report "OR failed" severity error;

        aluop <= "0010";        -- ADD
        wait for 10 ns;
        assert dataout = x"00000011" report "ADD failed" severity error;

        aluop <= "0110";        -- SUB
        wait for 10 ns;
        assert dataout = x"00000007" report "SUB failed" severity error;

        aluop <= "1100";        -- NOR
        wait for 10 ns;
        assert dataout = x"FFFFFFF2" report "NOR failed" severity error;

        aluop <= "0111";        -- SLT: is 12 < 5 ?  no
        wait for 10 ns;
        assert dataout = x"00000000" and zflag = '1' report "SLT false failed" severity error;

        data1 <= x"FFFFFFF6";   -- -10
        wait for 10 ns;         -- SLT: is -10 < 5 ?  yes
        assert dataout = x"00000001" and zflag = '0' report "SLT true failed" severity error;

        data1 <= x"00000005";
        aluop <= "0110";        -- SUB: 5 - 5 = 0, so the zero flag is set
        wait for 10 ns;
        assert dataout = x"00000000" and zflag = '1' report "zero flag failed" severity error;

        report "ALU test finished";
        wait;
    end process;

end sim;
