remove_design -all
set search_path {../lib}
set target_library {lsi_10k.db}
set link_library "* lsi_10k.db"

analyze -format verilog {../rtl/serial_clock_generator.v} 

elaborate serial_clock_generator

link 

check_design

current_design  serial_clock_generator

compile_ultra -no autoungroup

write_file -f verilog -hier -output_serial_clock_generator_netlist.v


 

