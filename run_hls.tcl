# Lab 3: HLS of C = A*A + B (10 x 10), solutions 1-4 (5-9: run_partition.tcl).
# Run from C:/Users/gwert/ITMO_Labs/soc:
#   vivado_hls -f lab3/run_hls.tcl

open_project -reset lab3
set_top matmul
add_files lab3/matmul.c
add_files -tb lab3/matmul_tb.c

proc setup {} {
    set_part {xc7a100tcsg324-1} -tool vivado
    create_clock -period 10 -name default
}

# 1. baseline, no directives
open_solution -reset "solution1"
setup
csim_design
csynth_design
cosim_design -rtl verilog -tool xsim -trace_level all

# 2. UNROLL of the inner loop over k
open_solution -reset "solution2"
setup
set_directive_unroll "matmul/prod"
csynth_design
cosim_design -rtl verilog -tool xsim

# 3. PIPELINE of the loop over j (the inner loop over k is unrolled by HLS)
open_solution -reset "solution3"
setup
set_directive_pipeline "matmul/col"
csynth_design
cosim_design -rtl verilog -tool xsim

# 4. PIPELINE of the loop over j + complete partitioning of A (every element is a register/port)
open_solution -reset "solution4"
setup
set_directive_pipeline "matmul/col"
set_directive_array_partition -type complete -dim 0 "matmul" A
csynth_design
cosim_design -rtl verilog -tool xsim

# IP of the baseline. Vivado 2019.1 builds the IP revision from the date and fails after 2021
# ("bad lexical cast"); run "python lab3/export_ip.py solution1" afterwards if this step fails.
open_solution "solution1"
catch { export_design -format ip_catalog }

exit
