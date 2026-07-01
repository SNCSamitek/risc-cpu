library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity reg_file is
  port(read_addr1, read_addr2, write_addr : in std_logic_vector(4 downto 0);
    clk, reset, reg_write : in std_logic;
    write_data : in std_logic_vector(31 downto 0);
    reg_read1, reg_read2 : out std_logic_vector(31 downto 0));
end reg_file;


architecture bev of reg_file is 
  constant ZERO32 : std_logic_vector(31 downto 0) := (others => '0');
  constant x0 : std_logic_vector(4 downto 0) := (others => '0'); 

  type reg_file_array is array (0 to 31) of std_logic_vector(31 downto 0);
  signal reg_file : reg_file_array := (others => ZERO32);

begin
  reg_read1 <= reg_file(to_integer(unsigned(read_addr1)));
  reg_read2 <= reg_file(to_integer(unsigned(read_addr2)));

  process(clk, reset)
  begin
    if reset = '1' then 
      reg_file <= (others => ZERO32);
    elsif rising_edge(clk) then 
      if reg_write = '1' and write_addr /= x0 then 
        reg_file(to_integer(unsigned(write_addr))) <= write_data;
      end if;
    end if;
  end process;

end bev;
