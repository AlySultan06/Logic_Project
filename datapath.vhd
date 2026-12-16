library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity datapath is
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
end datapath;

architecture Structural of datapath is

    component RegisterFile is
        Port (
            read_sel1  : in  STD_LOGIC_VECTOR(4 downto 0);
            read_sel2  : in  STD_LOGIC_VECTOR(4 downto 0);
            write_sel  : in  STD_LOGIC_VECTOR(4 downto 0);
            write_ena  : in  STD_LOGIC;
            clk        : in  STD_LOGIC;
            write_data : in  STD_LOGIC_VECTOR(31 downto 0);
            data1      : out STD_LOGIC_VECTOR(31 downto 0);
            data2      : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component ALU is
        Port (
            data1   : in  STD_LOGIC_VECTOR(31 downto 0);
            data2   : in  STD_LOGIC_VECTOR(31 downto 0);
            aluop   : in  STD_LOGIC_VECTOR(3 downto 0);
            dataout : out STD_LOGIC_VECTOR(31 downto 0);
            zflag   : out STD_LOGIC
        );
    end component;

    component next_pc is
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

    component sign_extend is
        Port (
            imm16 : in  STD_LOGIC_VECTOR(15 downto 0);
            imm32 : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal writereg_sig : STD_LOGIC_VECTOR(4 downto 0);
    signal reg_data1    : STD_LOGIC_VECTOR(31 downto 0);
    signal reg_data2    : STD_LOGIC_VECTOR(31 downto 0);
    signal sign_ext_out : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_src_b    : STD_LOGIC_VECTOR(31 downto 0);
    signal writeback_wd : STD_LOGIC_VECTOR(31 downto 0);
    signal zero_sig     : STD_LOGIC;

begin
    writereg_sig <= instr(15 downto 11) when regdst = '1' else instr(20 downto 16);

    alu_src_b <= sign_ext_out when alusrc = '1' else reg_data2;

    writeback_wd <= readdata when memtoreg = '1' else aluout;

    PC_UNIT : next_pc
        port map (
            clk        => clk,
            reset      => reset,
            jump       => jump,
            branch     => branch,
            zero      => zero_sig,
            instr_25_0 => instr(25 downto 0),
            sign_ext   => sign_ext_out,
            pc_out     => pc
        );

    SIGN_EXT : sign_extend
        port map (
            imm16 => instr(15 downto 0),
            imm32 => sign_ext_out
        );

    REG_FILE : RegisterFile
        port map (
            read_sel1  => instr(25 downto 21),
            read_sel2  => instr(20 downto 16),
            write_sel  => writereg_sig,
            write_ena  => regwrite,
            clk        => clk,
            write_data => writeback_wd,
            data1      => reg_data1,
            data2      => reg_data2
        );


    ALU : ALU
        port map (
            data1   => reg_data1,
            data2   => alu_src_b,
            aluop   => aluoperation,
            dataout => aluout,
            zflag   => zero_sig
        );

    zero      <= zero_sig;
    writedata <= reg_data2;

end Structural;