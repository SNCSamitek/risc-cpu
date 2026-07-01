library ieee;
use ieee.std_logic_1164.all;

package fet_pkg is 
  constant FET_NOR : std_logic_vector(1 downto 0) := "00"; -- increment normally pc + 4
  constant FET_PCIM : std_logic_vector(1 downto 0) := "01"; -- branch
  constant FET_JALR : std_logic_vector(1 downto 0) := "10"; --branch w link
end package;
