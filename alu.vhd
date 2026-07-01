library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.alu_pkg.all;

entity alu is 
  port(sel : in std_logic_vector(4 downto 0);
      a, b : in std_logic_vector(31 downto 0);
      result : out std_logic_vector(31 downto 0);
      isZero : out std_logic);
end alu;

architecture bev of alu is 
  signal res : std_logic_vector(31 downto 0);
begin
  process(sel, a, b)
    variable inter : std_logic_vector(63 downto 0);
    variable mulhsu : std_logic_vector(64 downto 0);
  begin
    res <= ZERO32;
    case sel is 
      when ALU_ADD => res <= std_logic_vector(signed(a) + signed(b));
      when ALU_SUB => res <= std_logic_vector(signed(a) - signed(b));
      when ALU_AND => res <= a and b;
      when ALU_OR => res <= a or b;
      when ALU_XOR => res <= a xor b;
      when ALU_SLL => res <= std_logic_vector(shift_left(unsigned(a),to_integer(unsigned(b(4 downto 0)))));
      when ALU_SRL => res <= std_logic_vector(shift_right(unsigned(a),to_integer(unsigned(b(4 downto 0)))));
      when ALU_SRA => res <= std_logic_vector(shift_right(signed(a),to_integer(unsigned(b(4 downto 0)))));
      when ALU_SLT =>  if signed(a) < signed(b) then res <= ONE32; else res <= ZERO32; end if;
      when ALU_SLTU =>  if unsigned(a) < unsigned(b) then res <= ONE32; else res<= ZERO32; end if;

      when ALU_MUL => 
        inter := std_logic_vector(signed(a) * signed(b));
        res <= inter(31 downto 0);
      when ALU_MULH => 
        inter := std_logic_vector(signed(a) * signed(b));
        res <= inter(63 downto 32);
      when ALU_MULHSU => 
        mulhsu := std_logic_vector(signed(a) * signed('0' & b));
        res <= mulhsu(63 downto 32);
      when ALU_MULHU => 
        inter := std_logic_vector(unsigned(a) * unsigned(b));
        res <= inter(63 downto 32);

      when ALU_DIV => res <= std_logic_vector(signed(a) / signed(b));
      when ALU_DIVU => res <= std_logic_vector(unsigned(a) / unsigned(b));
      when ALU_REM => res <= std_logic_vector(signed(a) rem signed(b));
      when ALU_REMU => res <= std_logic_vector(unsigned(a) rem unsigned(b));
      when others => res <= ZERO32;
    end case;
  end process;

  isZero <= '1' when res = ZERO32 else '0';
  result <= res;
end bev;
