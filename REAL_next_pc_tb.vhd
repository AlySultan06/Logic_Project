library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_next_pc is
end tb_next_pc;

architecture Behavioral of tb_next_pc is
    component next_pc
        Port (
            clk        : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            jump       : in  STD_LOGIC;
            branch     : in  STD_LOGIC;
            zero       : in  STD_LOGIC;
            instr_25_0 : in  STD_LOGIC_VECTOR(25 downto 0);
            sign_ext   : in  STD_LOGIC_VECTOR(31 downto 0);
            pc_out     : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal clk        : STD_LOGIC := '0';
    signal reset      : STD_LOGIC := '0';
    signal jump       : STD_LOGIC := '0';
    signal branch     : STD_LOGIC := '0';
    signal zero       : STD_LOGIC := '0';
    signal instr_25_0 : STD_LOGIC_VECTOR(25 downto 0) := (others => '0');
    signal sign_ext   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal pc_out     : STD_LOGIC_VECTOR(31 downto 0);

    signal sim_done   : BOOLEAN := FALSE;
    constant CLK_PERIOD : time := 10 ns;

    procedure check_step(
        signal s_jump       : out STD_LOGIC;
        signal s_branch     : out STD_LOGIC;
        signal s_zero       : out STD_LOGIC;
        signal s_instr_25_0 : out STD_LOGIC_VECTOR(25 downto 0);
        signal s_sign_ext   : out STD_LOGIC_VECTOR(31 downto 0);
        constant v_jump     : in  STD_LOGIC;
        constant v_branch   : in  STD_LOGIC;
        constant v_zero     : in  STD_LOGIC;
        constant v_instr    : in  STD_LOGIC_VECTOR(25 downto 0);
        constant v_sign_ext : in  STD_LOGIC_VECTOR(31 downto 0);
        constant expected   : in  STD_LOGIC_VECTOR(31 downto 0);
        constant msg        : in  STRING
    ) is
    begin
        s_jump       <= v_jump;
        s_branch     <= v_branch;
        s_zero       <= v_zero;
        s_instr_25_0 <= v_instr;
        s_sign_ext   <= v_sign_ext;

        wait until rising_edge(clk);
        wait for 1 ns; 

        assert pc_out = expected
            report msg & " | Expected: " & integer'image(to_integer(unsigned(expected))) &
                   " (0x" & to_hstring(expected) & ")" &
                   " Got: " & integer'image(to_integer(unsigned(pc_out))) &
                   " (0x" & to_hstring(pc_out) & ")"
            severity error;
    end procedure;

begin
    uut: next_pc
        port map (
            clk        => clk,
            reset      => reset,
            jump       => jump,
            branch     => branch,
            zero       => zero,
            instr_25_0 => instr_25_0,
            sign_ext   => sign_ext,
            pc_out     => pc_out
        );

    clk_process: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_process: process
        variable exp_pc : STD_LOGIC_VECTOR(31 downto 0);
    begin
        reset <= '1';
        wait for 7 ns; 
        assert pc_out = x"00000000"
            report "Async reset failed" severity error;

        wait until rising_edge(clk);
        reset <= '0';
        wait for 1 ns;

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '0', '0', (others => '0'), (others => '0'),
                   x"00000004", "PC+4 from 0");

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '0', '0', (others => '0'), (others => '0'),
                   x"00000008", "PC+4 from 4");

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '1', '0', (others => '0'), x"00000004",
                   x"0000000C", "Branch not taken (zero=0)");

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '1', '1', (others => '0'), x"00000003",
                   x"0000001C", "Forward branch taken");

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '1', '1', (others => '0'), x"FFFFFFFE",
                   x"00000018", "Backward branch taken");

        exp_pc := x"10000100";
        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '1', '0', '0', "00" & x"000040", (others => '0'),
                   exp_pc, "Direct jump");

        exp_pc := x"10000040";
        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '1', '1', '1', "00" & x"000010", x"00000020",
                   exp_pc, "Jump overrides taken branch");

        jump   <= '0';
        branch <= '0';
        zero   <= '0';
        reset  <= '1';
        wait for 1 ns;
        assert pc_out = x"00000000"
            report "Mid-execution reset failed" severity error;

        wait until rising_edge(clk);
        reset <= '0';
        wait for 1 ns;

        check_step(jump, branch, zero, instr_25_0, sign_ext,
                   '0', '0', '0', (others => '0'), (others => '0'),
                   x"00000004", "PC+4 after reset");

        report "ALL next_pc TESTS PASSED!" severity note;
        sim_done <= TRUE;
        wait;
    end process;
end Behavioral;
