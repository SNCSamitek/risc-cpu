library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cpu is 
  port(clk, reset : in std_logic);
end cpu;

architecture struct of cpu is 
  --alu 
  signal alu_opsel : std_logic_vector(4 downto 0);
  signal alu_in1, alu_in2 : std_logic_vector(31 downto 0);
  signal alu_result : std_logic_vector(31 downto 0);
  signal alu_isZero : std_logic;
  --fetch unit
  signal pc_mode : std_logic_vector(1 downto 0);
  signal branch_addr : std_logic_vector(31 downto 0);
  signal jalr_target : std_logic_vector(31 downto 0);
  signal fetch_addr : std_logic_vector(31 downto 0);
  signal pc_out : std_logic_vector(31 downto 0);
  signal pc_plus4 : std_logic_vector(31 downto 0);
  --instr decoder
  signal instruction : std_logic_vector(31 downto 0);
  signal opcode : std_logic_vector(6 downto 0);
  signal rd, rs1, rs2 : std_logic_vector(4 downto 0);
  signal funct3 : std_logic_vector(2 downto 0);
  signal funct7 : std_logic_vector(6 downto 0);
  signal imm : std_logic_vector(31 downto 0);
  --register file 
  signal read_addr1, read_addr2, write_addr : std_logic_vector(4 downto 0);
  signal reg_write : std_logic;
  signal reg_write_data : std_logic_vector(31 downto 0);
  signal reg_data1, reg_data2 : std_logic_vector(31 downto 0);
  --memory
  signal mem_address : std_logic_vector(11 downto 0);
  signal mem_data_out : std_logic_vector(31 downto 0);
  signal mem_data_in : std_logic_vector(31 downto 0);
  signal mem_write_en : std_logic;
  
  -- control unit
  signal alu_src : std_logic;
  signal mem_to_reg, read_mem : std_logic;

  -- extra signals for special instructions
  signal is_lui    : std_logic;
  signal is_auipc  : std_logic;
  signal is_jal    : std_logic;
  signal is_jalr   : std_logic;

begin 
  alu_inst : entity work.alu port map
  (sel => alu_opsel, a => alu_in1, b => alu_in2,
  result => alu_result, isZero => alu_isZero);

  register_file_inst : entity work.reg_file port map 
  (read_addr1 => read_addr1, read_addr2 => read_addr2, write_addr => write_addr,
    clk => clk, reset => reset, reg_write => reg_write,
    write_data => reg_write_data, reg_read1 => reg_data1, reg_read2 => reg_data2);

  instr_decoder_inst : entity work.instr_decoder port map
  (instruction => instruction, opcode => opcode, 
  rd => rd, rs1 => rs1, rs2 => rs2, funct3 => funct3, funct7 => funct7,
  imm => imm);

  --harvard architecture, THIS ONLY HAS DATA, NO INSTRUCTION!!!
  memory_inst : entity work.memory port map 
  (clk => clk, address => mem_address,
   mem_data_out => mem_data_out, mem_data_in => mem_data_in, write_en => mem_write_en);
  
  fetch_unit_inst : entity work.fetch_unit port map
  (clk => clk, reset => reset,
  pc_sel => pc_mode, branch_addr => fetch_addr,
  pc_out => pc_out, instruction_out => instruction);

  control_unit_inst : entity work.control_unit port map
  (opcode => opcode, funct7 => funct7, funct3 => funct3,
   isZero => alu_isZero, alu_opsel => alu_opsel,
   alu_src => alu_src, reg_write => reg_write, 
   mem_to_reg => mem_to_reg, write_mem => mem_write_en, read_mem => read_mem,
   pc_mode => pc_mode);

  -- opcode-based flags for special instructions
  is_lui   <= '1' when opcode = "0110111" else '0';
  is_auipc <= '1' when opcode = "0010111" else '0';
  is_jal   <= '1' when opcode = "1101111" else '0';
  is_jalr  <= '1' when opcode = "1100111" else '0';

  -- register file address wiring
  read_addr1 <= rs1;
  read_addr2 <= rs2;
  write_addr <= rd;

  -- ALU input muxing
  -- alu_in1: normally rs1, but pc for AUIPC, and 0 for LUI
  -- alu_in2: normally rs2 or imm depending on alu_src, controlled below
  alu_in1 <= (others => '0') when is_lui   = '1' else
             pc_out when is_auipc = '1' else reg_data1;

  alu_in2 <= imm when alu_src = '1' else reg_data2;

  -- data memory wiring
  mem_address <= alu_result(11 downto 0);
  mem_data_in <= reg_data2;

  -- pc + 4 (needed for JAL/JALR writeback)
  pc_plus4 <= std_logic_vector(unsigned(pc_out) + 8);

  -- writeback mux: ALU result, memory data, or pc+4 (for JAL/JALR)
  reg_write_data <= mem_data_out when mem_to_reg = '1' else
                    pc_plus4 when (is_jal = '1' or is_jalr = '1') else alu_result;

  -- branch/jump target addresses
  branch_addr <= std_logic_vector(unsigned(pc_out) + unsigned(imm));  -- branches, JAL
  jalr_target <= std_logic_vector(unsigned(reg_data1) + unsigned(imm)); -- JALR: rs1 + imm

  -- fetch unit always receives whichever target is relevant;
  -- pc_mode (from control unit) picks whether it's actually used
  fetch_addr <= jalr_target when is_jalr = '1' else branch_addr;
end struct;
