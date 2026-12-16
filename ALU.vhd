library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port ( 
        data1   : in  STD_LOGIC_VECTOR (31 downto 0);
        data2   : in  STD_LOGIC_VECTOR (31 downto 0);
        aluop   : in  STD_LOGIC_VECTOR (3 downto 0);
        dataout : out STD_LOGIC_VECTOR (31 downto 0);
        zflag   : out STD_LOGIC
    );
end ALU;

architecture Behavioral of ALU is
    signal result : STD_LOGIC_VECTOR (31 downto 0);
begin

    process(data1, data2, aluop)
    begin
        case aluop is
            when "0000" =>  
                result <= data1 and data2;
                
            when "0001" =>  
                result <= data1 or data2;
                
            when "0010" =>  
                result <= std_logic_vector(unsigned(data1) + unsigned(data2));
                
            when "0110" =>  
                result <= std_logic_vector(unsigned(data1) - unsigned(data2));
                
            when "1100" =>  
                result <= data1 nor data2;
                
            when "0111" =>  
                if (signed(data1) < signed(data2)) then
                    result <= x"00000001"; 
                else
                    result <= x"00000000";
                end if;
                
            when others =>
                result <= (others => '0'); 
        end case;
    end process;

    dataout <= result;
    zflag   <= '1' when result = x"00000000" else '0';

end Behavioral;
