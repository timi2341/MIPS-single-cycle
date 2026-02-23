library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity mem_unit is
Port (
    --inputs
    signal clk:in std_logic;
    signal btn:in std_logic;
    signal mem_wr:in std_logic;
    signal alu_res_in:in std_logic_vector(31 downto 0);
    signal rd2:in std_logic_vector(31 downto 0);-- is actually the data to be written in memory
    --outputs
    signal mem_data:out std_logic_vector(31 downto 0);
    signal alu_res_out:out std_logic_vector(31 downto 0)
    );
end mem_unit;

architecture Behavioral of mem_unit is
    signal alu_res_intermediar:std_logic_vector(31 downto 0);
    type ram_type is array (0 to 31) of std_logic_vector(31 downto 0);-- 16 cuvinte a cate 16 biti
    signal ram : ram_type := (
        0=>X"0000_0000",
        1=>X"0000_0005",
        2=>X"0000_0006",
        3=>X"8000_0005",
        4=>X"0000_0003",
        5=>X"0000_000F", 
        6=>X"8000_0007",
        others=>X"0000_0000");
begin
    alu_res_out<=alu_res_intermediar;
    alu_res_intermediar<=alu_res_in;
    
    --ram mem
    process(clk)
    begin
        if rising_edge(clk) then
            if btn='1' then
                if mem_wr = '1' then
                    ram(conv_integer(alu_res_in(6 downto 2))) <= rd2;
                end if;
            end if;
        end if;
    end process;
    mem_data <= ram(conv_integer(alu_res_in));
    

end Behavioral;
