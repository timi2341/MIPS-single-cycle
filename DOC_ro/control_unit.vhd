library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity control_unit is
Port (
    signal code:in std_logic_vector(5 downto 0);
    --control signals output
    signal reg_dst:out std_logic;                  
    signal ext_op:out std_logic;                   
    signal alu_src:out std_logic;                  
    signal br:out std_logic;                       
    signal jmp:out std_logic;                      
    signal alu_op:out std_logic_vector(1 downto 0);
    signal mem_wr:out std_logic;                   
    signal reg_wr:out std_logic;                   
    signal mem_to_reg:out std_logic               
);
end control_unit;

architecture Behavioral of control_unit is
    signal out_vec:std_logic_vector(9 downto 0);
begin
    
    process(code)
    begin
        case code is
            --                           alu op
            when "000000"=>out_vec<=B"1100_10_0000";--tip r
            when "001101"=>out_vec<=B"0110_11_0000";--ori
            when "001000"=>out_vec<=B"0111_00_0000";--addi
            when "000001"=>out_vec<=B"0001_01_0010";--bgez
            when "100011"=>out_vec<=B"0111_00_0100";--lw
            when "101011"=>out_vec<=B"0011_00_1000";--sw
            when "000111"=>out_vec<=B"0001_01_0010";--bgtz
            when "000100"=>out_vec<=B"0001_01_0010";--beq
            when "000010"  =>out_vec<=B"0000_00_0001";--jump
            when others  =>
        end case;
    end process;
    
    --signals written as vector in process for readability
    reg_dst<=out_vec(9);
    reg_wr<=out_vec(8);
    alu_src<=out_vec(7);
    ext_op<=out_vec(6);
    alu_op<=out_vec(5 downto 4);
    mem_wr<=out_vec(3);
    mem_to_reg<=out_vec(2);
    br<=out_vec(1);
    jmp<=out_vec(0);

end Behavioral;
