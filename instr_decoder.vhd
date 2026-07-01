library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity instr_decoder is 
  port(instruction : in std_logic_vector(31 downto 0);
        opcode : out std_logic_vector(6 downto 0);
        rd, rs1, rs2 : out std_logic_vector(4 downto 0);
        funct3 : out std_logic_vector(2 downto 0);
        funct7 : out std_logic_vector(6 downto 0);
        imm : out std_logic_vector(31 downto 0));
end instr_decoder;


architecture bev of instr_decoder is 
  signal op : std_logic_vector(6 downto 0);
begin
  op <= instruction(6 downto 0);
  rd     <= instruction(11 downto 7);
  funct3 <= instruction(14 downto 12);
  rs1    <= instruction(19 downto 15);
  rs2    <= instruction(24 downto 20);
  funct7 <= instruction(31 downto 25);

  process(op, instruction)
  begin
    case op is 
      when "0010011" | "0000011" | "1100111" | "1110011" | "0001111" =>  -- I-type
      imm <= (31 downto 12 => instruction(31)) & instruction(31 downto 20);

    when "0100011" =>  -- s-type, imm is 20 bits
      imm <= (31 downto 12 => instruction(31)) & 
             instruction(31 downto 25) & instruction(11 downto 7);

    when "1100011" =>  -- b-type, imm is 19 bits
      imm <= (31 downto 13 => instruction(31)) & instruction(31) & 
             instruction(7) & instruction(30 downto 25) & 
             instruction(11 downto 8) & '0';

    when "0110111" | "0010111" =>  -- u-type, imm is 20 bits
      imm <= instruction(31 downto 12) & (11 downto 0 => '0');

    when "1101111" =>  -- j-type, imm is 11 bits
      imm <= (31 downto 21 => instruction(31)) & instruction(31) & 
             instruction(19 downto 12) & instruction(20) & 
             instruction(30 downto 21) & '0';

    when others =>  -- R-type, no immediate
      imm <= (others => '0');
    end case;
  end process;

  opcode <= op;

end bev;
