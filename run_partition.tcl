# Lab 3: ARRAY_PARTITION variants for A and B, all with PIPELINE of the loop over j.
#   vivado_hls -f lab3/run_partition.tcl   (from C:/Users/gwert/ITMO_Labs/soc)
open_project lab3
set_top matmul

proc variant {name parts} {
    open_solution -reset $name
    set_part {xc7a100tcsg324-1} -tool vivado
    create_clock -period 10 -name default
    set_directive_pipeline "matmul/col"
    foreach {arr dim} $parts {
        set_directive_array_partition -type complete -dim $dim "matmul" $arr
    }
    csynth_design
    cosim_design -rtl verilog -tool xsim
}

variant solution5 {A 1}
variant solution6 {A 2}
variant solution7 {A 1 B 1}
variant solution8 {A 2 B 2}
variant solution9 {A 0 B 0}

exit
