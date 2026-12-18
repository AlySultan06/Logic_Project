library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mips is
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
end mips;

architecture Structural of mips is

    component control is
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

    component ALUControl is
        port (
            alu_op  : in  std_logic_vector(1 downto 0);
            funct   : in  std_logic_vector(5 downto 0);
            alu_ctl : out std_logic_vector(3 downto 0)
        );
    end component;

    component datapath is
        Port (
            clk       : in  STD_LOGIC;
            reset     : in  STD_LOGIC;
            instr     : in  STD_LOGIC_VECTOR(31 downto 0);
            readdata  : in  STD_LOGIC_VECTOR(31 downto 0);
            regdst    : in  STD_LOGIC;
            jump      : in  STD_LOGIC;
            branch    : in  STD_LOGIC;
            memtoreg  : in  STD_LOGIC;
            aluop     : in  STD_LOGIC_VECTOR(3 downto 0);
            alusrc    : in  STD_LOGIC;
            regwrite  : in  STD_LOGIC;
            zero      : out STD_LOGIC;
            pc        : out STD_LOGIC_VECTOR(31 downto 0);
            aluout    : buffer STD_LOGIC_VECTOR(31 downto 0);
            writedata : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal regdst_sig   : STD_LOGIC;
    signal regwrite_sig : STD_LOGIC;
    signal alusrc_sig   : STD_LOGIC;
    signal memtoreg_sig : STD_LOGIC;
    signal memread_sig  : STD_LOGIC;
    signal branch_sig   : STD_LOGIC;
    signal jump_sig     : STD_LOGIC;
    signal aluop_2bit   : STD_LOGIC_VECTOR(1 downto 0);
    signal alu_ctl_4bit : STD_LOGIC_VECTOR(3 downto 0);
    signal zero_sig     : STD_LOGIC;
    signal aluout_sig   : STD_LOGIC_VECTOR(31 downto 0);

begin

    CTRL_UNIT : control
        port map (
            opcode   => instr(31 downto 26),
            regdst   => regdst_sig,
            regwrite => regwrite_sig,
            alusrc   => alusrc_sig,
            memtoreg => memtoreg_sig,
            memread  => memread_sig,
            memwrite => memwrite,
            aluop    => aluop_2bit,
            branch   => branch_sig,
            jump     => jump_sig
        );

    ALU_CTRL_UNIT : ALUControl
        port map (
            alu_op  => aluop_2bit,
            funct   => instr(5 downto 0),
            alu_ctl => alu_ctl_4bit
        );

    DP_UNIT : datapath
        port map (
            clk       => clk,
            reset     => reset,
            instr     => instr,
            readdata  => readdata,
            regdst    => regdst_sig,
            jump      => jump_sig,
            branch    => branch_sig,
            memtoreg  => memtoreg_sig,
            aluop     => alu_ctl_4bit,
            alusrc    => alusrc_sig,
            regwrite  => regwrite_sig,
            zero      => zero_sig,
            pc        => pc,
            aluout    => aluout_sig,
            writedata => writedata
        );

    aluout <= aluout_sig;

end Structural;