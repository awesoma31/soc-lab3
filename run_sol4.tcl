# Lab 3: solution 4 only.   vivado_hls -f lab3/run_sol4.tcl   (from C:/Users/gwert/ITMO_Labs/soc)
open_project lab3
set_top matmul

open_solution -reset "solution4"
set_part {xc7a100tcsg324-1} -tool vivado
create_clock -period 10 -name default
set_directive_pipeline "matmul/col"
set_directive_array_partition -type complete -dim 0 "matmul" A
csynth_design
cosim_design -rtl verilog -tool xsim

exit
