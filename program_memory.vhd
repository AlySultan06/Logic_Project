library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Program (instruction) memory: ROM of 64 words, read only.
-- Input is the word address (PC(7 downto 2)).
entity program_memory is
    port ( addr  : in  STD_LOGIC_VECTOR(5 downto 0);
           instr : out STD_LOGIC_VECTOR(31 downto 0) );
end program_memory;

architecture behavioral of program_memory is
    type rom_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal rom : rom_type := (
        0  => x"20020005",  -- addi $2,$0,5
        1  => x"2003000c",  -- addi $3,$0,12
        2  => x"2067fff7",  -- addi $7,$3,-9
        3  => x"00e22025",  -- or   $4,$7,$2
        4  => x"00642824",  -- and  $5,$3,$4
        5  => x"00a42820",  -- add  $5,$5,$4
        6  => x"10a7000a",  -- beq  $5,$7,end
        7  => x"0064202a",  -- slt  $4,$3,$4
        8  => x"10800001",  -- beq  $4,$0,around
        9  => x"20050000",  -- addi $5,$0,0
        10 => x"00e2202a",  -- slt  $4,$7,$2
        11 => x"00853820",  -- add  $7,$4,$5
        12 => x"00e23822",  -- sub  $7,$7,$2
        13 => x"ac670044",  -- sw   $7,68($3)
        14 => x"8c020050",  -- lw   $2,80($0)
        15 => x"08000011",  -- j    end
        16 => x"20020001",  -- addi $2,$0,1
        17 => x"ac020054",  -- sw   $2,84($0)
        others => x"00000000"
    );
begin
    instr <= rom(to_integer(unsigned(addr)));
end behavioral;
