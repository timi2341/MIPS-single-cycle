library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.std_logic_arith.ALL;
use IEEE.std_logic_signed.ALL;


entity ex_unit is
Port ( 
    --inputs
    signal rd1:in std_logic_vector(31 downto 0);
    signal rd2:in std_logic_vector(31 downto 0);
    signal ext_imm:in std_logic_vector(31 downto 0);
    signal sa:in std_logic_vector(4 downto 0);
    signal func:in std_logic_vector(5 downto 0);
    signal pc4:in std_logic_vector(31 downto 0);
    --control signals
    signal alu_src:in std_logic;
    signal alu_op:in std_logic_vector(1 downto 0);
    --outputs
    signal alu_res:out std_logic_vector(31 downto 0);
    signal br_addr:out std_logic_vector(31 downto 0);
    --control signal when zero
    signal gtz:out std_logic
    
);
end ex_unit;

architecture Behavioral of ex_unit is
    signal op1:std_logic_vector(31 downto 0);
    signal op2:std_logic_vector(31 downto 0);
    signal res:std_logic_vector(31 downto 0);
    signal alu_ctrl:std_logic_vector(2 downto 0);
    signal sa_internal:std_logic_vector(4 downto 0);
begin
    alu_res<= res; 
    op2<=rd2 when alu_src='0' else ext_imm;
    br_addr<=pc4+(ext_imm(29 downto 0)&"00");
    op1<=rd1; 
    
    process(res)
    begin
        if res(31)='1'then 
            gtz<='0';
        else
            if res=X"0000_0000"then
                gtz<='0';
            else
                gtz<='1';
            end if;
        end if;
    end process;

    --alu control unit
    process(alu_op,func,sa)
    begin
        case  alu_op is
            when "10"=>
                sa_internal<=sa;
                case func is --type r instr
                    when "100000"=>alu_ctrl<="000";-- add
                    when "100010"=>alu_ctrl<="100";-- and
                    when "100101"=>alu_ctrl<="010";-- or
                    when "100100"=>alu_ctrl<="001";-- sub
                    when "000000"=>alu_ctrl<="101";-- sll
                    when "000010"=>alu_ctrl<="011";-- srl
                    
                    when "100110"=>alu_ctrl<="110";-- xor
                    when "000011"=>alu_ctrl<="111";-- sra
                    
                    
                    when others=>
                end case;
            when "11"=>alu_ctrl<="010";sa_internal<="00000";
            when "00"=>alu_ctrl<="000";sa_internal<="00000";
            when "01"=>alu_ctrl<="100";sa_internal<="00000";
            when others=>
            
        end case;
    end process;
    
    --actual alu unit
    process(rd1,op2,alu_ctrl,res,sa)
    begin
        case alu_ctrl is
            when "001" =>res <= to_stdlogicvector(to_bitvector(rd1 and op2) sll conv_integer(sa));
            when "100" =>res <= to_stdlogicvector(to_bitvector(signed(rd1) -   signed(op2)) sll conv_integer(sa));
            when "010" =>res <= to_stdlogicvector(to_bitvector(rd1 or   op2) sll conv_integer(sa));
            when "000"=>res <= to_stdlogicvector(to_bitvector(signed(rd1) +   signed(op2)) sll conv_integer(sa));
            when "101"=>res <= to_stdlogicvector(to_bitvector(op2) sll conv_integer(sa));--sll
            when "011"=>res <= to_stdlogicvector(to_bitvector(op2) srl conv_integer(sa));--srl
            
            when "110"=>res <= to_stdlogicvector(to_bitvector(rd1 xor op2) sll conv_integer(sa));--xor
            when "111"=>res <= to_stdlogicvector(to_bitvector(op2) sra conv_integer(sa));--sra
            
            
            when others=>
        end case;
    end process;

    

end Behavioral;
