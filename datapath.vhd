library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath is
    port(
        clk, reset   : in STD_LOGIC;
        instr        : in STD_LOGIC_VECTOR(31 downto 0);
        zero         : out STD_LOGIC;
        aluoperation : in STD_LOGIC_VECTOR(3 downto 0);
        regwrite     : in STD_LOGIC;
        aluout       : buffer STD_LOGIC_VECTOR(31 downto 0)
    );
end datapath;

architecture Behavioral of datapath is

    component registerFile is
        port (
            read_sel1  : in std_logic_vector(4 downto 0);
            read_sel2  : in std_logic_vector(4 downto 0);
            write_sel  : in std_logic_vector(4 downto 0);
            write_ena  : in std_logic;
            clk        : in std_logic;
            write_data : in std_logic_vector(31 downto 0);
            data1      : out std_logic_vector(31 downto 0);
            data2      : out std_logic_vector(31 downto 0)
        );
    end component;

    component ALU is
        Port ( 
            data1   : in  STD_LOGIC_VECTOR (31 downto 0);
            data2   : in  STD_LOGIC_VECTOR (31 downto 0);
            aluop   : in  STD_LOGIC_VECTOR (3 downto 0);
            dataout : out STD_LOGIC_VECTOR (31 downto 0);
            zflag   : out STD_LOGIC
        );
    end component;

    signal reg_data1  : STD_LOGIC_VECTOR(31 downto 0);
    signal reg_data2  : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_result : STD_LOGIC_VECTOR(31 downto 0);

begin

    RF_inst : registerFile
        port map (
            read_sel1  => instr(25 downto 21),
            read_sel2  => instr(20 downto 16),
            write_sel  => instr(15 downto 11),
            write_ena  => regwrite,
            clk        => clk,
            write_data => alu_result,
            data1      => reg_data1,
            data2      => reg_data2
        );

    ALU_inst : ALU
        port map (
            data1   => reg_data1,
            data2   => reg_data2,
            aluop   => aluoperation,
            dataout => alu_result,
            zflag   => zero
        );

    aluout <= alu_result;

end Behavioral;
