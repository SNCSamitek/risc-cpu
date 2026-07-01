vsim -voptargs=+acc work.cpu
radix hexadecimal

# add signals to wave window
add wave /cpu/register_file_inst/reg_file
add wave /cpu/clk
add wave /cpu/reset
add wave /cpu/instruction
add wave /cpu/memory_inst/mem_block
add wave /cpu/mem_write_en
add wave /cpu/fetch_unit_inst/memory/mem_block
add wave /cpu/mem_data_out
add wave /cpu/alu_result
add wave /cpu/register_file_inst/reg_file(2)
add wave /cpu/register_file_inst/reg_file(8)
add wave /cpu/register_file_inst/reg_file(11)
add wave /cpu/reg_write
add wave /cpu/write_addr
add wave /cpu/imm
add wave /cpu/pc_out

add list *

# clock starts LOW, rises at 5ns, period 10ns
force clk 0 0ns, 1 5ns -r 10ns
force reset 1


# run 15ns - reset releases while clock is LOW
# so next rising edge at 20ns is the first clean fetch
run 15ns
force reset 0
run 500000ns
write list sim_list.txt
