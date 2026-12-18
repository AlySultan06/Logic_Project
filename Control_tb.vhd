library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity control_tb is
end control_tb;

architecture Behaviour of control_tb is

    component control
        port (
            opcode   : in  std_logic_vector(5 downto 0);
            regdst   : out std_logic;
            regwrite : out std_logic;
            alusrc   : out std_logic;
            memtoreg : out std_logic;
            memread  : out std_logic;
            memwrite : out std_logic;
            aluop    : out std_logic_vector(1 downto 0);
            branch   : out std_logic;
            jump     : out std_logic
        );
    end component;

    signal opcode_tb   : std_logic_vector(5 downto 0) := (others => '0');
    signal regdst_tb   : std_logic;
    signal regwrite_tb : std_logic;
    signal alusrc_tb   : std_logic;
    signal memtoreg_tb : std_logic;
    signal memread_tb  : std_logic;
    signal memwrite_tb : std_logic;
    signal aluop_tb    : std_logic_vector(1 downto 0);
    signal branch_tb   : std_logic;
    signal jump_tb     : std_logic;

    constant STEP_DELAY : time := 10 ns;

begin

    uut: control
        port map (
            opcode   => opcode_tb,
            regdst   => regdst_tb,
            regwrite => regwrite_tb,
            alusrc   => alusrc_tb,
            memtoreg => memtoreg_tb,
            memread  => memread_tb,
            memwrite => memwrite_tb,
            aluop    => aluop_tb,
            branch   => branch_tb,
            jump     => jump_tb
        );

    stim_proc: process
        procedure check_ctrl(
            constant op           : in std_logic_vector(5 downto 0);
            constant exp_regdst   : in std_logic;
            constant exp_regwrite : in std_logic;
            constant exp_alusrc   : in std_logic;
            constant exp_memtoreg : in std_logic;
            constant exp_memread  : in std_logic;
            constant exp_memwrite : in std_logic;
            constant exp_aluop    : in std_logic_vector(1 downto 0);
            constant exp_branch   : in std_logic;
            constant exp_jump     : in std_logic;
            constant msg          : in string
        ) is
        begin
            opcode_tb <= op;
            wait for STEP_DELAY;

            assert regdst_tb = exp_regdst
                report "FAIL [" & msg & "]: regdst expected " & std_logic'image(exp_regdst) &
                       ", got " & std_logic'image(regdst_tb) severity error;

            assert regwrite_tb = exp_regwrite
                report "FAIL [" & msg & "]: regwrite expected " & std_logic'image(exp_regwrite) &
                       ", got " & std_logic'image(regwrite_tb) severity error;

            assert alusrc_tb = exp_alusrc
                report "FAIL [" & msg & "]: alusrc expected " & std_logic'image(exp_alusrc) &
                       ", got " & std_logic'image(alusrc_tb) severity error;

            assert memtoreg_tb = exp_memtoreg
                report "FAIL [" & msg & "]: memtoreg expected " & std_logic'image(exp_memtoreg) &
                       ", got " & std_logic'image(memtoreg_tb) severity error;

            assert memread_tb = exp_memread
                report "FAIL [" & msg & "]: memread expected " & std_logic'image(exp_memread) &
                       ", got " & std_logic'image(memread_tb) severity error;

            assert memwrite_tb = exp_memwrite
                report "FAIL [" & msg & "]: memwrite expected " & std_logic'image(exp_memwrite) &
                       ", got " & std_logic'image(memwrite_tb) severity error;

            assert aluop_tb = exp_aluop
                report "FAIL [" & msg & "]: aluop mismatch" severity error;

            assert branch_tb = exp_branch
                report "FAIL [" & msg & "]: branch expected " & std_logic'image(exp_branch) &
                       ", got " & std_logic'image(branch_tb) severity error;

            assert jump_tb = exp_jump
                report "FAIL [" & msg & "]: jump expected " & std_logic'image(exp_jump) &
                       ", got " & std_logic'image(jump_tb) severity error;
        end procedure;
    begin

        check_ctrl("000000", '1', '1', '0', '0', '0', '0', "10", '0', '0', "R-format");

        check_ctrl("100011", '0', '1', '1', '1', '1', '0', "00", '0', '0', "lw");

        check_ctrl("101011", '0', '0', '1', '0', '0', '1', "00", '0', '0', "sw");

        check_ctrl("000100", '0', '0', '0', '0', '0', '0', "01", '1', '0', "beq");

        check_ctrl("000010", '0', '0', '0', '0', '0', '0', "00", '0', '1', "j");

        check_ctrl("001000", '0', '1', '1', '0', '0', '0', "00", '0', '0', "addi");

        check_ctrl("111111", '0', '0', '0', '0', '0', '0', "00", '0', '0', "OTHERS default");

        report "Control unit testbench completed successfully." severity note;
        wait;
    end process;

end Behaviour;
