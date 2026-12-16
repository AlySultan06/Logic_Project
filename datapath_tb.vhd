library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath_tb is
end datapath_tb;

architecture sim of datapath_tb is
    component datapath is
        port(
            clk, reset   : in STD_LOGIC;
            instr        : in STD_LOGIC_VECTOR(31 downto 0);
            zero         : out STD_LOGIC;
            aluoperation : in STD_LOGIC_VECTOR(3 downto 0);
            regwrite     : in STD_LOGIC;
            aluout       : buffer STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal clk          : STD_LOGIC := '0';
    signal reset        : STD_LOGIC := '0';
    signal instr        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal zero         : STD_LOGIC;
    signal aluoperation : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal regwrite     : STD_LOGIC := '0';
    signal aluout       : STD_LOGIC_VECTOR(31 downto 0);
    signal sim_done     : boolean := false;

    constant clk_period : time := 10 ns;
begin
    uut: datapath
        port map (
            clk          => clk,
            reset        => reset,
            instr        => instr,
            zero         => zero,
            aluoperation => aluoperation,
            regwrite     => regwrite,
            aluout       => aluout
        );

    clk_process : process
    begin
        if not sim_done then
            clk <= '0';
            wait for clk_period/2;
            clk <= '1';
            wait for clk_period/2;
        else
            wait;
        end if;
    end process;

    stim_proc: process
    begin
        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        -- 1. NOR $1, $0, $0 -> $1 = 0xFFFFFFFF
        instr <= "000000" & "00000" & "00000" & "00001" & "00000" & "100111";
        aluoperation <= "1100";
        regwrite <= '1';
        wait for clk_period;

        -- 2. ADD $2, $1, $1 -> $2 = 0xFFFFFFFE
        instr <= "000000" & "00001" & "00001" & "00010" & "00000" & "100000";
        aluoperation <= "0010";
        regwrite <= '1';
        wait for clk_period;

        -- 3. SUB $3, $1, $2 -> $3 = 0x00000001
        instr <= "000000" & "00001" & "00010" & "00011" & "00000" & "100010";
        aluoperation <= "0110";
        regwrite <= '1';
        wait for clk_period;

        -- 4. SLT $4, $2, $3 -> (-2 < 1) = 0x00000001
        instr <= "000000" & "00010" & "00011" & "00100" & "00000" & "101010";
        aluoperation <= "0111";
        regwrite <= '1';
        wait for clk_period;

        -- 5. AND $5, $1, $3 -> 0x00000001
        instr <= "000000" & "00001" & "00011" & "00101" & "00000" & "100100";
        aluoperation <= "0000";
        regwrite <= '1';
        wait for clk_period;

        -- 6. OR $6, $2, $3 -> 0xFFFFFFFF
        instr <= "000000" & "00010" & "00011" & "00110" & "00000" & "100101";
        aluoperation <= "0001";
        regwrite <= '1';
        wait for clk_period;

        -- 7. SUB $7, $3, $4 -> 0x00000000, zero = '1'
        instr <= "000000" & "00011" & "00100" & "00111" & "00000" & "100010";
        aluoperation <= "0110";
        regwrite <= '1';
        wait for clk_period;

        regwrite <= '0';
        sim_done <= true;
        wait;
    end process;
end sim;
