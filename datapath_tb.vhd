library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath_tb is
end datapath_tb;

architecture Behavioral of datapath_tb is

    component datapath is
        Port (
            clk          : in  STD_LOGIC;
            reset        : in  STD_LOGIC;
            instr        : in  STD_LOGIC_VECTOR(31 downto 0);
            readdata     : in  STD_LOGIC_VECTOR(31 downto 0);
            regdst       : in  STD_LOGIC;
            jump         : in  STD_LOGIC;
            branch       : in  STD_LOGIC;
            memtoreg     : in  STD_LOGIC;
            aluop        : in  STD_LOGIC_VECTOR(3 downto 0);
            alusrc       : in  STD_LOGIC;
            regwrite     : in  STD_LOGIC;
            zero         : out STD_LOGIC;
            pc           : out STD_LOGIC_VECTOR(31 downto 0);
            aluout       : buffer STD_LOGIC_VECTOR(31 downto 0);
            writedata    : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal clk          : STD_LOGIC := '0';
    signal reset        : STD_LOGIC := '0';
    signal instr        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal readdata     : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal regdst       : STD_LOGIC := '0';
    signal jump         : STD_LOGIC := '0';
    signal branch       : STD_LOGIC := '0';
    signal memtoreg     : STD_LOGIC := '0';
    signal aluop        : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal alusrc       : STD_LOGIC := '0';
    signal regwrite     : STD_LOGIC := '0';
    signal zero         : STD_LOGIC;
    signal pc           : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout       : STD_LOGIC_VECTOR(31 downto 0);
    signal writedata    : STD_LOGIC_VECTOR(31 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    UUT : datapath
        port map (
            clk          => clk,
            reset        => reset,
            instr        => instr,
            readdata     => readdata,
            regdst       => regdst,
            jump         => jump,
            branch       => branch,
            memtoreg     => memtoreg,
            aluop        => aluop,
            alusrc       => alusrc,
            regwrite     => regwrite,
            zero         => zero,
            pc           => pc,
            aluout       => aluout,
            writedata    => writedata
        );

    
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
    begin
        reset <= '1';
        wait for CLK_PERIOD;
        reset <= '0';

        instr <= x"20020005";
        regdst <= '0'; jump <= '0'; branch <= '0'; memtoreg <= '0';
        aluoperation <= "0010"; alusrc <= '1'; regwrite <= '1';
        wait for CLK_PERIOD;

        instr <= x"2003000c";
        wait for CLK_PERIOD;

        instr <= x"00432020";
        regdst <= '1'; alusrc <= '0'; aluoperation <= "0010"; regwrite <= '1';
        wait for CLK_PERIOD;

        instr <= x"ac040050";
        regdst <= '0'; alusrc <= '1'; aluoperation <= "0010"; regwrite <= '0';
        wait for CLK_PERIOD;

        instr <= x"8c050050";
        readdata <= x"00000011";
        regdst <= '0'; alusrc <= '1'; memtoreg <= '1'; aluoperation <= "0010"; regwrite <= '1';
        wait for CLK_PERIOD;

        instr <= x"10850001";
        readdata <= (others => '0');
        branch <= '1'; memtoreg <= '0'; alusrc <= '0'; aluoperation <= "0110"; regwrite <= '0';
        wait for CLK_PERIOD;

        instr <= x"08000011";
        branch <= '0'; jump <= '1';
        wait for CLK_PERIOD;

        jump <= '0';
        wait;
    end process;

end Behavioral;
