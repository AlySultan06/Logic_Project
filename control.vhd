library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity control is
  port (
    opcode   : in std_logic_vector(5 downto 0);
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
end control;


architecture Behaviour of control is
begin
    process(opcode)
    begin
        regdst <= '0';
        regwrite <= '0';
        alusrc <= '0';
        memtoreg <= '0';
        memread <= '0';
        memwrite <= '0';
        aluop <= "00";
        branch <= '0';
        jump <= '0';

        case opcode is 
            when "000000" => -- R-format
            regdst <= '1';
            alusrc <= '0';
            memtoreg <= '0';
            regwrite <= '1';
            memread <= '0';
            memwrite <= '0';
            branch <= '0';
            jump <= '0';
            aluop <= "10";

            when "100011" => -- Lw
            regdst <= '0';
            alusrc <= '1';
            memtoreg <= '1';
            regwrite <= '1';
            memread <= '1';
            memwrite <= '0';
            branch <= '0';
            jump <= '0';
            aluop <= "00";

            when "101011" => -- Sw
            regdst <= '0';
            alusrc <= '1';
            memtoreg <= '0';
            regwrite <= '0';
            memread <= '0';
            memwrite <= '1';
            branch <= '0';
            jump <= '0';
            aluop <= "00";

            when "000100" => -- Beq
            regdst <= '0';
            alusrc <= '0';
            memtoreg <= '0';
            regwrite <= '0';
            memread <= '0';
            memwrite <= '0';
            branch <= '1';
            jump <= '0';
            aluop <= "01";

            when "000010" => -- J
            regdst <= '0';
            alusrc <= '0';
            memtoreg <= '0';
            regwrite <= '0';
            memread <= '0';
            memwrite <= '0';
            branch <= '0';
            jump <= '1';
            aluop <= "00";

            when "001000" => -- addi
            regdst <= '0';
            alusrc <= '1';
            memtoreg <= '0';
            regwrite <= '1';
            memread <= '0';
            memwrite <= '0';
            branch <= '0';
            jump <= '0';
            aluop <= "00";

            when others =>
                null;

        end case;
    end process;
end Behaviour;