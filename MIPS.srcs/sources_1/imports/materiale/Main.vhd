library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Main is
  Port ( 
    signal clk:in std_logic;
    signal btnd:in std_logic;
    signal btnu:in std_logic;
    signal btnc:in std_logic;
    signal btnl:in std_logic;
    signal btnr:in std_logic;
    signal cat: out std_logic_vector(6 downto 0); 
    signal sw: in std_logic_vector(15 downto 0); 
    signal an: out std_logic_vector(3 downto 0); 
    signal led:out std_logic_vector(15 downto 0);
    signal ean:out std_logic_vector(3 downto 0);-- am basys 3 cu un modul  de ssd extern si acestea sunt semnalele pentru anozii si catozii externi
    signal ecat:out std_logic_vector(7 downto 0)
    );
end Main;

architecture Behavioral of Main is
    signal btnc_d:std_logic;
    signal btnd_d:std_logic;
    signal data:std_logic_vector(31 downto 0):=X"0000_0000";--for SSD
    signal instr:std_logic_vector(31 downto 0):=X"0000_0000";
    signal pc4:std_logic_vector(31 downto 0):=X"0000_0000";--pc+4
    signal pc_out:std_logic_vector(31 downto 0):=X"0000_0000";
    signal br_addr:std_logic_vector(31 downto 0):=X"0000_0000";
    signal jmpAddr:std_logic_vector(31 downto 0):=X"0000_0000";
    signal mem_data:std_logic_vector(31 downto 0):=X"0000_0000";
    --inputs for instr decode
    signal wr_data:std_logic_vector(31 downto 0):=X"0000_0000";
    --outputs for instr decode
    signal rd1:std_logic_vector(31 downto 0):=X"0000_0000";
    signal rd2:std_logic_vector(31 downto 0):=X"0000_0000";
    signal func:std_logic_vector(5 downto 0):="000000";
    signal ext_imm:std_logic_vector(31 downto 0):=X"0000_0000";
    signal sha:std_logic_vector(4 downto 0):="00000";
    --outputs for alu
    signal alu_res:std_logic_vector(31 downto 0):=X"0000_0000";
    signal alu_res_out:std_logic_vector(31 downto 0):=X"0000_0000";
    --control signals
     
    signal reg_dst:std_logic;
    signal ext_op:std_logic;
    signal alu_src:std_logic;
    signal br:std_logic;
    signal jmp:std_logic;
    signal alu_op:std_logic_vector(1 downto 0); 
    signal mem_wr:std_logic;
    signal reg_wr:std_logic;
    signal mem_to_reg:std_logic; 
    
    --control signal as vector
    
    signal gtz:std_logic; 
    signal pcsrc:std_logic;
    
begin
    
    
    led(10 downto 0)<= gtz&
                       reg_dst&
                       reg_wr&
                       alu_src&
                       ext_op&
                       alu_op&
                       mem_wr&
                       mem_to_reg&
                       br&
                       jmp;
    
    process(sw,instr,pc4,rd1,rd2,ext_imm,alu_res,mem_data,wr_data)
    begin
        case sw(2 downto 0) is
            when "000" =>data<=instr;
            when "001" =>data<=pc4;   
            when "010" =>data<=rd1;
            when "011" =>data<=rd2;
            when "100" =>data<=ext_imm;
            when "101" =>data<=alu_res;
            when "110" =>data<=mem_data;
            when others =>data<=wr_data;
        end case;
    end process;
    
    
    pcsrc<= gtz and br;--this is the signal to jump at brAddr 
    wr_data<=mem_data when mem_to_reg='1' else alu_res_out;
    jmpAddr<=pc4(31 downto 28)&instr(25 downto 0)&"00";
    
    if_block: entity WORK.instr_fetch port map(
        clk=>clk,
        btn=>btnc_d,
        rst=>btnd_d,
        jmp=>jmp,
        pcsrc=>pcsrc,
        pc4=>pc4,
        jmpAddr=>jmpAddr,
        brAddr=>br_addr,
        --outputs
        instr=>instr,
        pc_out=>pc_out
    );
    instr_decode_block: entity WORK.instr_decode port map(
        --inputs
        clk=>clk,
        btn=>btnc_d,
        reg_wr=>reg_wr,
        reg_dst=>reg_dst,
        ext_op=>ext_op,
        write_data=>wr_data,
        instr=>instr(25 downto 0),
        ---outputs
        rd1=>rd1,
        rd2=>rd2,
        func=>func,
        shift_amount=>sha,
        ext_imm=>ext_imm
    );
    control_unit:entity WORK.control_unit port map(
        code=>instr(31 downto 26),
        reg_dst=>reg_dst,
        ext_op=>ext_op,
        alu_src=>alu_src,
        br=>br,
        jmp=>jmp,
        alu_op=>alu_op,
        mem_wr=>mem_wr,
        reg_wr=>reg_wr,
        mem_to_reg=>mem_to_reg
    );
    
    execution_unit: entity WORK.ex_unit port map(
        --inputs
        rd1=>rd1,
        rd2=>rd2,
        ext_imm=>ext_imm, 
        sa=>sha,
        func=>func,
        pc4=>pc4,
        alu_src=>alu_src, 
        alu_op=>alu_op,
        --outputs      
        alu_res=>alu_res,
        br_addr=>br_addr,
        gtz=>gtz
    );
    mem_unit: entity WORK.mem_unit port map(
        clk=>clk,
        btn=>btnc_d,
        mem_wr=>mem_wr,
        alu_res_in=>alu_res,
        rd2=>rd2,
        --outputs
        mem_data=>mem_data,
        alu_res_out=>alu_res_out
    );
    mpg_center: entity WORK.MPG port map(
        btn=>btnc,
        clk=>clk,
        en=>btnc_d
    );
    mpg_down: entity WORK.MPG port map(
        btn=>btnd,
        clk=>clk,
        en=>btnd_d
    );
    display:entity WORK.SSD_8EXT port map(
        clk=>clk,
        icat=>cat,
        ian=>an,
        ecat=>ecat,
        ean=>ean,
        data=>data
    );

end Behavioral;
