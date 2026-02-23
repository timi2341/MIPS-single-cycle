library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity instr_fetch is
  Port ( 
    --input flags
    signal clk:in std_logic ;
    signal btn:in std_logic ;
    signal rst:in std_logic ;
    signal jmp:in std_logic;
    signal pcsrc:in std_logic;
    --input data
    signal jmpAddr:in std_logic_vector(31 downto 0);
    signal brAddr:in std_logic_vector(31 downto 0);
    --outputs
    signal pc4:out std_logic_vector(31 downto 0);
    signal instr:out std_logic_vector(31 downto 0);
    signal pc_out:out std_logic_vector(31 downto 0)
    
  );
end instr_fetch;

architecture Behavioral of instr_fetch is
    signal pcIn: std_logic_vector(31 downto 0):=X"0000_0000";
    signal pc: std_logic_vector(31 downto 0):=X"0000_0000";--actual reg for storing value of pc
    signal pc4_internal: std_logic_vector(31 downto 0):=X"0000_0000";
    signal instr_internal: std_logic_vector(31 downto 0):=X"0000_0000";
    signal pcsrc_vec: std_logic_vector(31 downto 0):=X"0000_0000";
    type instr_rom is array (0 to 31) of std_logic_vector(31 downto 0);
    signal instr_mem:instr_rom:=(
        --test code for load and store
--        0=>X"8C01_0005",--l
--        1=>X"AC01_0000",--s
--        2=>X"8C01_0000",--l
        
        0=>  X"8C01_0001",--10001100000000010000000000000001--lw $1,$0,1
        1=>  X"8C23_0001",--10001100001000110000000000000001--lw $3,$1,1
        2=>  X"1C60_0001",--00011100011000000000000000000001--bgtz $3,1
        3=>  X"1CA0_0003",--00011100101000000000000000000011--jmp to 8 aka bgtz $5,3
        4=>  X"0062_2022",--00000000011000100010000000100010--sub $4,$3,$2
        5=>  X"1C80_0001",--00011100100000000000000000000001--bgtz $4,1
        6=>  X"0003_1020",--00000000000000110001000000100000--add $2,$0,$3
        7=>  X"0025_0822",--00000000001001010000100000100010--sub $1,$1,$5
        8=>  X"1C20_FFF8",--00011100001000001111111111111000--bgtz $1,-8
        9=>  X"AC02_0000",--10101100000000100000000000000000--sw $2,$0,0
        others=>X"0000_0000"
        
    );
    
    
begin

    --process for updating pc
    process(clk,rst)
    begin
        if rst='1' then
            pc<=X"00000000";
        elsif rising_edge (clk) then
            if btn='1' then
                pc<=pcIn;
            end if;
        end if;
    end process;
    
    pc4_internal<= pc+X"00000004";
    pc4<=pc4_internal;
    
    pcsrc_vec<=pc4_internal when pcsrc='0' else brAddr;
    pcIn<=jmpAddr when jmp='1' else pcsrc_vec;
    
    instr_internal<=instr_mem(conv_integer(pc(6 downto 2)));
    
    instr<=instr_internal;
    pc_out<=pc;
    
    
    

end Behavioral;
