library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.fet_pkg.all;
use work.alu_pkg.all;


entity control_unit is 
  port(opcode, funct7 : in std_logic_vector(6 downto 0);
        funct3 : in std_logic_vector(2 downto 0);
        isZero : in std_logic;
        alu_opsel : out std_logic_vector(4 downto 0);
        alu_src, reg_write, mem_to_reg : out std_logic;
        write_mem, read_mem : out std_logic;
        pc_mode : out std_logic_vector(1 downto 0));
end control_unit;


architecture bev of control_unit is 

begin
  process(opcode, funct7, funct3)
    variable comb : std_logic_vector(9 downto 0);
  begin 
    comb := funct7 & funct3;
    --default values
    alu_opsel <= ALU_ADD;
    alu_src <= '0'; -- 0 means register, 1 means immediate value
    reg_write <= '0'; -- are we writing to register?
    mem_to_reg <= '0'; -- memory to register?
    write_mem <= '0'; -- are we writing to memory?
    read_mem <= '0'; -- are we reading from memory?
    pc_mode <= FET_NOR; -- pc mode, useful for branch n shi

    case opcode is
      when "0110011" => --RS1, RS2 -> RD
  reg_write <= '1';
        case comb is -- comb is funct7 & funct3
          when "0000000000" => alu_opsel <= ALU_ADD; 
          when "0100000000" => alu_opsel <= ALU_SUB; 
          when "0000000111" => alu_opsel <= ALU_AND; 
          when "0000000110" => alu_opsel <= ALU_OR;
          when "0000000100" => alu_opsel <= ALU_XOR; 
          when "0000000001" => alu_opsel <= ALU_SLL; 
          when "0000000101" => alu_opsel <= ALU_SRL;
          when "0100000101" => alu_opsel <= ALU_SRA;
          when "0000000010" => alu_opsel <= ALU_SLT; 
          when "0000000011" => alu_opsel <= ALU_SLTU; 
          when "0000001000" => alu_opsel <= ALU_MUL;
          when "0000001001" => alu_opsel <= ALU_MULH;
          when "0000001010" => alu_opsel <= ALU_MULHSU;
          when "0000001011" => alu_opsel <= ALU_MULHU;
          when "0000001100" => alu_opsel <= ALU_DIV;
          when "0000001101" => alu_opsel <= ALU_DIVU;
          when "0000001110" => alu_opsel <= ALU_REM;
          when "0000001111" => alu_opsel <= ALU_REMU;
          when others => alu_opsel <= ALU_ADD;
        end case;

      when "0010011" => -- math with imm values
        alu_src <= '1'; -- imm values
        reg_write <= '1'; -- we can write to registers
        case comb is
          when "0000000000" => alu_opsel <= ALU_ADD;  -- funct7=0, funct3=000
          when "0000000111" => alu_opsel <= ALU_AND;  -- funct3=111
          when "0000000110" => alu_opsel <= ALU_OR;
          when "0000000100" => alu_opsel <= ALU_XOR;
          when "0000000010" => alu_opsel <= ALU_SLT;
          when "0000000011" => alu_opsel <= ALU_SLTU;
          when "0000000001" => alu_opsel <= ALU_SLL;  -- funct7=0000000, funct3=001
          when "0000000101" => alu_opsel <= ALU_SRL;  -- funct7=0000000, funct3=101
          when "0100000101" => alu_opsel <= ALU_SRA;  -- funct7=0100000, funct3=101
          when others       => alu_opsel <= ALU_ADD;
        end case;
      when "0000011" =>  -- load instructions
        reg_write <= '1'; -- write to reg
        mem_to_reg <= '1'; -- from mem to reg
        read_mem <= '1'; -- we need to read mem
        alu_src <= '1'; -- address is imm
        -- alu operation is by default set to ALU_ADD
        -- all loads use ALU_ADD!

      when "0100011" =>  -- store instructions
        alu_src <= '1'; -- address is imm 
        write_mem <= '1';
      
      when "1100011" => -- BRANCH
        case funct3 is 
          when "000" => -- BEQ
            alu_opsel <= ALU_SUB;
            if isZero = '1' then pc_mode <= FET_PCIM; end if;
          when "001" => -- BNE
            alu_opsel <= ALU_SUB;
            if isZero = '0' then pc_mode <= FET_PCIM; end if;
          when "100" => -- BLT
            alu_opsel <= ALU_SLT;
            if isZero = '0' then pc_mode <= FET_PCIM; end if; 
          when "101" => -- BGE
            alu_opsel <= ALU_SLT;
            if isZero = '1' then pc_mode <= FET_PCIM; end if;
          when "110" => -- BLTU
            alu_opsel <= ALU_SLTU;
            if isZero = '0' then pc_mode <= FET_PCIM; end if;
          when "111" => -- BGEU
            alu_opsel <= ALU_SLTU;
            if isZero = '1' then pc_mode <= FET_PCIM; end if;
          when others => null;
        end case;

      when "0110111" => -- LUI
        alu_src   <= '1';
        reg_write <= '1';
        alu_opsel <= ALU_ADD; -- a should be forced to 0, result = imm

      when "0010111" => -- AUIPC
        alu_src   <= '1';
        reg_write <= '1';
        alu_opsel <= ALU_ADD; -- a forced to pc at top level, result = pc+imm

      when "1101111" => -- JAL, branch/jump to imm value w link
        reg_write <= '1';
        pc_mode   <= FET_PCIM;
        -- rd <= pc+4

      when "1100111" => -- JALR, branch/jump to address in register w link
        reg_write <= '1';
        alu_src   <= '1';
        pc_mode   <= FET_JALR;
        -- rd <= pc+4 

      when others =>
        null;

    end case;
  end process;
end bev;
