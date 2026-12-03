# Lab 3: real timing and resources of the HLS RTL after Vivado synthesis, placement and routing.
# Vivado 2019.1 cannot run "export_design -flow impl" after 2021 (IP revision bug), so the
# generated Verilog is implemented directly, out of context, with a 10 ns clock on ap_clk;
# inputs and outputs are timed against ap_clk (external memory/registers clocked by ap_clk).
#   vivado -mode batch -source lab3/impl_check.tcl -tclargs solution1 solution2 ...
# Results: lab3/impl/<solution>_timing.rpt, _util.rpt and lab3/impl/summary.txt

set lab3 [file normalize [file dirname [info script]]]
set out  [file join $lab3 impl]
file mkdir $out
set xdc [file join $out clock.xdc]
set f [open $xdc w]
puts $f {create_clock -period 10.000 -name ap_clk [get_ports ap_clk]}
puts $f {set_input_delay  -clock ap_clk 0.000 [get_ports -filter {DIRECTION == IN && NAME != ap_clk}]}
puts $f {set_output_delay -clock ap_clk 0.000 [all_outputs]}
close $f

set sum [open [file join $out summary.txt] a]
foreach sol $argv {
    remove_files -quiet [get_files -quiet]
    read_verilog [glob [file join $lab3 $sol syn verilog *.v]]
    read_xdc $xdc
    synth_design -top matmul -part xc7a100tcsg324-1 -mode out_of_context
    opt_design
    if {[catch {place_design; route_design} err]} {
        report_utilization -file [file join $out ${sol}_util.rpt]
        set lut [llength [get_cells -hier -filter {PRIMITIVE_GROUP == LUT}]]
        set dsp [llength [get_cells -hier -filter {PRIMITIVE_GROUP == MULT}]]
        puts $sum [format "%s PLACE FAILED (after synthesis LUT=%d DSP=%d)" $sol $lut $dsp]
        flush $sum
        close_design
        continue
    }
    report_timing_summary -file [file join $out ${sol}_timing.rpt]
    report_utilization    -file [file join $out ${sol}_util.rpt]
    set wns [get_property SLACK [get_timing_paths -max_paths 1 -setup]]
    set lut [llength [get_cells -hier -filter {PRIMITIVE_GROUP == LUT}]]
    set ff  [llength [get_cells -hier -filter {PRIMITIVE_GROUP == FLOP_LATCH}]]
    set dsp [llength [get_cells -hier -filter {PRIMITIVE_GROUP == MULT}]]
    puts $sum [format "%s WNS=%s LUT=%d FF=%d DSP=%d" $sol $wns $lut $ff $dsp]
    flush $sum
    close_design
}
close $sum
