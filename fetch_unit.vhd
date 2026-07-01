library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.fet_pkg.all;
use work.alu_pkg.all;

entity fetch_unit is
  port(clk, reset : in std_logic;
        pc_sel : in std_logic_vector(1 downto 0);
        branch_addr : in std_logic_vector(31 downto 0);
        pc_out : out std_logic_vector(31 downto 0);
        instruction_out : out std_logic_vector(31 downto 0));
end fetch_unit;

architecture bev of fetch_unit is 
  signal pc : std_logic_vector(31 downto 0);
  signal pc_current : std_logic_vector(31 downto 0);
begin
  -- harvard architecture, THIS ONE ONLY CONTAINS INSTRUCTIONS!!!!!
  memory : entity work.memory 
  port map(clk => clk, write_en => '0', address => pc(11 downto 0), 
  mem_data_in => (others => '0'), mem_data_out => instruction_out);
  --pc register
  process(clk, reset)
  begin
    if reset = '1' then 
      pc <= ZERO32;
    elsif rising_edge(clk) then 
      case pc_sel is 
        when FET_NOR => pc <= std_logic_vector(unsigned(pc) + 4);
        when others => pc <= branch_addr;
      end case;
    end if;
  end process;

  pc_out <= pc;
end bev;


