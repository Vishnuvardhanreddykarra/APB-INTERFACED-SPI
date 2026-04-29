#Liberty files are needed for logical and physical netlist designs
set search_path "./"
set link_library " "

set_app_var enable_lint true

configure_lint_setup -goal lint_rtl

analyze -verbose -format verilog "../rtl/top_module_spi.v ../rtl/APB_slave_interface.v ../rtl/shift_register.v ../rtl/slave_select.v ../rtl/serial_clock_generator.v"

elaborate top_module_spi

check_lint

report_lint -verbose -file report_top_module_spi.txt

