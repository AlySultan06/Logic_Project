library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Main_module is
    port (
        CLK       : in  STD_LOGIC;
        RST       : in  STD_LOGIC;
        Writedata : out STD_LOGIC_VECTOR(31 downto 0);
        dataadr   : out STD_LOGIC_VECTOR(31 downto 0);
        memwrite  : out STD_LOGIC
    );
end Main_module;

architecture Structural of Main_module is

    component mips is
        Port (
            clk       : in  STD_LOGIC;
            reset     : in  STD_LOGIC;
            instr     : in  STD_LOGIC_VECTOR(31 downto 0);
            readdata  : in  STD_LOGIC_VECTOR(31 downto 0);
            pc        : out STD_LOGIC_VECTOR(31 downto 0);
            memwrite  : out STD_LOGIC;
            aluout    : out STD_LOGIC_VECTOR(31 downto 0);
            writedata : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component program_memory is
        port (
            addr  : in  STD_LOGIC_VECTOR(5 downto 0);
            instr : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component data_memory is
        port (
            clk : in  STD_LOGIC;
            we  : in  STD_LOGIC;
            a   : in  STD_LOGIC_VECTOR(31 downto 0);
            wd  : in  STD_LOGIC_VECTOR(31 downto 0);
            rd  : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal pc_sig        : STD_LOGIC_VECTOR(31 downto 0);
    signal instr_sig     : STD_LOGIC_VECTOR(31 downto 0);
    signal readdata_sig  : STD_LOGIC_VECTOR(31 downto 0);
    signal writedata_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout_sig    : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite_sig  : STD_LOGIC;

begin

    MIPS_CORE : mips
        port map (
            clk       => CLK,
            reset     => RST,
            instr     => instr_sig,
            readdata  => readdata_sig,
            pc        => pc_sig,
            memwrite  => memwrite_sig,
            aluout    => aluout_sig,
            writedata => writedata_sig
        );

    INSTR_MEM : program_memory
        port map (
            addr  => pc_sig(7 downto 2),
            instr => instr_sig
        );

    DATA_MEM : data_memory
        port map (
            clk => CLK,
            we  => memwrite_sig,
            a   => aluout_sig,
            wd  => writedata_sig,
            rd  => readdata_sig
        );

    Writedata <= writedata_sig;
    dataadr   <= aluout_sig;
    memwrite  <= memwrite_sig;

end Structural;