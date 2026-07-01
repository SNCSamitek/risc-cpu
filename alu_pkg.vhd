library ieee;
use ieee.std_logic_1164.all;

package alu_pkg is 
  constant ONE32 : std_logic_vector(31 downto 0) := X"00000001";
  constant ZERO32 : std_logic_vector(31 downto 0) := (others => '0');

  constant ALU_ADD   : std_logic_vector(4 downto 0) := "00000";
  constant ALU_SUB   : std_logic_vector(4 downto 0) := "00001";
  constant ALU_AND   : std_logic_vector(4 downto 0) := "00010";
  constant ALU_OR    : std_logic_vector(4 downto 0) := "00011";
  constant ALU_XOR   : std_logic_vector(4 downto 0) := "00100";
  constant ALU_SLL   : std_logic_vector(4 downto 0) := "00101";
  constant ALU_SRL   : std_logic_vector(4 downto 0) := "00110";
  constant ALU_SRA   : std_logic_vector(4 downto 0) := "00111";
  constant ALU_SLT   : std_logic_vector(4 downto 0) := "01000";
  constant ALU_SLTU  : std_logic_vector(4 downto 0) := "01001";
  constant ALU_MUL   : std_logic_vector(4 downto 0) := "01010";
  constant ALU_MULH  : std_logic_vector(4 downto 0) := "01011";
  constant ALU_MULHSU: std_logic_vector(4 downto 0) := "01100";
  constant ALU_MULHU : std_logic_vector(4 downto 0) := "01101";
  constant ALU_DIV   : std_logic_vector(4 downto 0) := "01110";
  constant ALU_DIVU  : std_logic_vector(4 downto 0) := "01111";
  constant ALU_REM   : std_logic_vector(4 downto 0) := "10000";
  constant ALU_REMU  : std_logic_vector(4 downto 0) := "10001";
end alu_pkg;

