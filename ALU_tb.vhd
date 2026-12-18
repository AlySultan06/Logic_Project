library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU_tb is
end ALU_tb;

architecture Behavioral of ALU_tb is

    component ALU
        Port (
            data1   : in  STD_LOGIC_VECTOR (31 downto 0);
            data2   : in  STD_LOGIC_VECTOR (31 downto 0);
            aluop   : in  STD_LOGIC_VECTOR (3 downto 0);
            dataout : out STD_LOGIC_VECTOR (31 downto 0);
            zflag   : out STD_LOGIC
        );
    end component;

    signal data1_tb   : STD_LOGIC_VECTOR (31 downto 0) := (others => '0');
    signal data2_tb   : STD_LOGIC_VECTOR (31 downto 0) := (others => '0');
    signal aluop_tb   : STD_LOGIC_VECTOR (3 downto 0)  := (others => '0');
    signal dataout_tb : STD_LOGIC_VECTOR (31 downto 0);
    signal zflag_tb   : STD_LOGIC;

    constant STEP_DELAY : time := 10 ns;

begin

    uut: ALU
        port map (
            data1   => data1_tb,
            data2   => data2_tb,
            aluop   => aluop_tb,
            dataout => dataout_tb,
            zflag   => zflag_tb
        );

    stim_proc: process
        procedure check_alu(
            constant d1       : in STD_LOGIC_VECTOR(31 downto 0);
            constant d2       : in STD_LOGIC_VECTOR(31 downto 0);
            constant op       : in STD_LOGIC_VECTOR(3 downto 0);
            constant exp_out  : in STD_LOGIC_VECTOR(31 downto 0);
            constant exp_zero : in STD_LOGIC;
            constant msg      : in string
        ) is
        begin
            data1_tb <= d1;
            data2_tb <= d2;
            aluop_tb <= op;
            wait for STEP_DELAY;

            assert dataout_tb = exp_out
                report "FAIL [" & msg & "]: dataout mismatch. Expected " &
                       integer'image(to_integer(unsigned(exp_out))) &
                       " (hex check), got " &
                       integer'image(to_integer(unsigned(dataout_tb)))
                severity error;

            assert zflag_tb = exp_zero
                report "FAIL [" & msg & "]: zflag mismatch. Expected " &
                       std_logic'image(exp_zero) & ", got " &
                       std_logic'image(zflag_tb)
                severity error;
        end procedure;
    begin
        check_alu(x"F0F0AA55", x"FF005555", "0000", x"F0000055", '0', "AND non-zero");
        check_alu(x"AAAAAAAA", x"55555555", "0000", x"00000000", '1', "AND zero flag");

        check_alu(x"F0000000", x"0000000F", "0001", x"F000000F", '0', "OR non-zero");
        check_alu(x"00000000", x"00000000", "0001", x"00000000", '1', "OR zero flag");

        check_alu(x"00000010", x"00000020", "0010", x"00000030", '0', "ADD normal");
        check_alu(x"FFFFFFFF", x"00000001", "0010", x"00000000", '1', "ADD wrap-around zero");

        check_alu(x"00000050", x"00000020", "0110", x"00000030", '0', "SUB positive");
        check_alu(x"12345678", x"12345678", "0110", x"00000000", '1', "SUB zero flag");

        check_alu(x"F0F0F0F0", x"0F0F0000", "1100", x"00000F0F", '0', "NOR non-zero");
        check_alu(x"FFFFFFFF", x"00000000", "1100", x"00000000", '1', "NOR zero flag");

        check_alu(x"00000005", x"0000000A", "0111", x"00000001", '0', "SLT 5 < 10");
        check_alu(x"0000000A", x"00000005", "0111", x"00000000", '1', "SLT 10 < 5");
        check_alu(x"FFFFFFF6", x"00000001", "0111", x"00000001", '0', "SLT -10 < 1");
        check_alu(x"00000001", x"FFFFFFF6", "0111", x"00000000", '1', "SLT 1 < -10");
        check_alu(x"FFFFFFF0", x"FFFFFFF0", "0111", x"00000000", '1', "SLT -16 < -16");

        check_alu(x"12345678", x"87654321", "1010", x"00000000", '1', "OTHERS default zero");

        report "ALU testbench completed successfully." severity note;
        wait;
    end process;

end Behavioral;
