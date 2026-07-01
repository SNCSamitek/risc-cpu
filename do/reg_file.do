add wave *
radix hexadecimal

force reset 1
force clk 0 0ns, 1 5ns -r 10ns

force reset 0
force reg_write 1
force write_data 00000001
force write_addr A 
run 20ns

force write_data 00010000
force write_addr B
run 20ns
