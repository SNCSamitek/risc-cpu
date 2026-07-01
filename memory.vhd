library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity memory is 
  port(clk, write_en : in std_logic;
      address : in std_logic_vector(11 downto 0);
      mem_data_in : in std_logic_vector(31 downto 0);
      mem_data_out : out std_logic_vector(31 downto 0));
end memory;

architecture bev of memory is

  type memory_array_type is array(0 to 4095) of std_logic_vector(7 downto 0);
  signal addr : unsigned(11 downto 0);
  signal mem_block : memory_array_type := (others => X"00");
begin

  addr <= unsigned(address);
  mem_data_out <= mem_block(to_integer(addr+3)) &
                  mem_block(to_integer(addr+2)) &
                  mem_block(to_integer(addr+1)) &
                  mem_block(to_integer(addr));

  process(clk)
  begin
    if rising_edge(clk) then 
      if write_en = '1' then
        mem_block(to_integer(addr)) <= mem_data_in(7 downto 0);
        mem_block(to_integer(addr+1)) <= mem_data_in(15 downto 8);
        mem_block(to_integer(addr+2)) <= mem_data_in(23 downto 16);
        mem_block(to_integer(addr+3)) <= mem_data_in(31 downto 24);
      end if;
    end if;
  end process;
end bev;
