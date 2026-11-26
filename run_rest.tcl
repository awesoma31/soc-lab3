# Lab 3: solutions 2 and 3 only (solution1 is already done).
#   vivado_hls -f lab3/run_rest.tcl   (from C:/Users/gwert/ITMO_Labs/soc)
open_project lab3
set_top matmul

open_solution -reset "solution2"
set_part {xc7a100tcsg324-1} -tool vivado
create_clock -period 10 -name default
set_directive_unroll "matmul/prod"
csynth_design
cosim_design -rtl verilog -tool xsim

open_solution -reset "solution3"
set_part {xc7a100tcsg324-1} -tool vivado
create_clock -period 10 -name default
set_directive_pipeline "matmul/col"
csynth_design
cosim_design -rtl verilog -tool xsim

exit
