# Lab 3: UNROLL of different loops and how far it goes within 240 DSP48 of xc7a100t.
#   vivado_hls -f lab3/run_unroll.tcl   (from C:/Users/gwert/ITMO_Labs/soc)
# Environment variable ONLY="solution13 ..." limits the run to the listed solutions.
open_project lab3
set_top matmul

proc variant {name body} {
    if {[info exists ::env(ONLY)] && [lsearch $::env(ONLY) $name] < 0} { return }
    open_solution -reset $name
    set_part {xc7a100tcsg324-1} -tool vivado
    create_clock -period 10 -name default
    eval $body
    if {[catch {csynth_design} e]} { puts "VARIANT $name csynth failed: $e"; return }
    if {[catch {cosim_design -rtl verilog -tool xsim} e]} { puts "VARIANT $name cosim failed: $e" }
}

# 10 copies of the k-loop, A stays one memory
variant solution10 {
    set_directive_unroll "matmul/col"
}
# 10 multipliers, all of A available at once
variant solution11 {
    set_directive_unroll "matmul/prod"
    set_directive_array_partition -type complete -dim 0 "matmul" A
}
# 100 multipliers: a whole row of C per iteration of the i-loop
variant solution12 {
    set_directive_unroll "matmul/col"
    set_directive_unroll "matmul/prod"
    set_directive_array_partition -type complete -dim 0 "matmul" A
    set_directive_array_partition -type complete -dim 2 "matmul" B
    set_directive_array_partition -type complete -dim 2 "matmul" C
}
# 200 multipliers: two rows of C per iteration (largest unroll under 240 DSP)
variant solution13 {
    set_directive_unroll -factor 2 "matmul/row"
    set_directive_unroll "matmul/col"
    set_directive_unroll "matmul/prod"
    set_directive_array_partition -type complete -dim 0 "matmul" A
    set_directive_array_partition -type complete -dim 2 "matmul" B
    set_directive_array_partition -type complete -dim 2 "matmul" C
}
# full unroll: 1000 multipliers, more than 240 DSP (HLS estimate only)
variant solution14 {
    set_directive_unroll "matmul/row"
    set_directive_unroll "matmul/col"
    set_directive_unroll "matmul/prod"
    set_directive_array_partition -type complete -dim 0 "matmul" A
    set_directive_array_partition -type complete -dim 0 "matmul" B
    set_directive_array_partition -type complete -dim 0 "matmul" C
}

exit
