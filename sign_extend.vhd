library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sign_extend is
    Port (
        imm16 : in  STD_LOGIC_VECTOR(15 downto 0);
        imm32 : out STD_LOGIC_VECTOR(31 downto 0)
    );
end sign_extend;

architecture Behavioral of sign_extend is
begin
    imm32 <= (31 downto 16 => imm16(15)) & imm16;
end Behavioral;