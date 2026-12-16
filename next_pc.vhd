library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity next_pc is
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
end next_pc;

architecture Behavioral of next_pc is
    signal pc_reg        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal pc_plus_4     : STD_LOGIC_VECTOR(31 downto 0);
    signal branch_offset : STD_LOGIC_VECTOR(31 downto 0);
    signal branch_target : STD_LOGIC_VECTOR(31 downto 0);
    signal jump_target   : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_branch_mux : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_next       : STD_LOGIC_VECTOR(31 downto 0);
    signal pcsrc         : STD_LOGIC;
begin
    pc_plus_4 <= std_logic_vector(unsigned(pc_reg) + 4);
    branch_offset <= sign_ext(29 downto 0) & "00";
    branch_target <= std_logic_vector(unsigned(pc_plus_4) + unsigned(branch_offset));

    jump_target <= pc_plus_4(31 downto 28) & instr_25_0 & "00";

    pcsrc         <= branch and zero;
    pc_branch_mux <= branch_target when pcsrc = '1' else pc_plus_4;

    pc_next <= jump_target when jump = '1' else pc_branch_mux;

    process(clk, reset)
    begin
        if reset = '1' then
            pc_reg <= (others => '0');
        elsif rising_edge(clk) then
            pc_reg <= pc_next;
        end if;
    end process;

    pc_out <= pc_reg;
end Behavioral;