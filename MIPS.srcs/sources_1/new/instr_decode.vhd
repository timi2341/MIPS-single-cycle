library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity instr_decode is
  Port ( 
    signal clk:in std_logic ;
    signal btn:in std_logic ;
    signal reg_wr:in std_logic ;
    signal reg_dst:in std_logic ;
    signal ext_op:in std_logic ;
    signal write_data:in std_logic_vector(31 downto 0);
    signal instr:in std_logic_vector(25 downto 0);--check lab 6 for why 26 bit-- rest  used for op code
    
    
    
    
    ---out
    signal rd1:out std_logic_vector(31 downto 0);
    signal rd2:out std_logic_vector(31 downto 0);
    signal func:out std_logic_vector(5 downto 0);--cod pt instr register
    signal shift_amount:out std_logic_vector(4 downto 0);
    signal ext_imm:out std_logic_vector(31 downto 0)
    
    
  );
end instr_decode;

architecture Behavioral of instr_decode is
    signal wr_addr: std_logic_vector(4 downto 0);
    signal ext: std_logic_vector(15 downto 0);
    type reg_array is array(0 to 31) of std_logic_vector(31 downto 0);
    signal reg_file : reg_array:= (
        0=>X"0000_0000",
        1=>X"0000_0000",
        2=>X"7FFF_FFFF",
        3=>X"0000_0000",
        4=>X"0000_0000",
        5=>X"0000_0001",
        others=>X"00000000"
        );
    
begin
    wr_addr<=instr(15 downto 11)when reg_dst='1' else instr(20 downto 16);
    
    process(clk)
    begin
        if rising_edge(clk) then
            if btn='1' then
                if reg_wr = '1' then
                    reg_file(conv_integer(wr_addr)) <= write_data;
                end if;
            end if;
        end if;
    end process;
    --citire asincrona
    rd1 <= reg_file(conv_integer(instr(25 downto 21)));--ra1
    rd2 <= reg_file(conv_integer(instr(20 downto 16)));--ra2
    
    func<=instr(5 downto 0);
    shift_amount<=instr(10 downto 6);
    ext<=(others=>'0') when ext_op='0' else (others=>instr(15));
    ext_imm<=ext & instr(15 downto 0); 

end Behavioral;
