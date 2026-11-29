# Set target module
if {$argc > 0} {
    set module $1
} else {
    set module DE1_SoC
}
# Create work library
vlib work
# Compile the package first, then compile its consumers and the PLL simulation model.
set sv_files [lsearch -all -inline -not -exact [glob *.sv] blackjack_pkg.sv]
vlog +define+SIMULATION blackjack_pkg.sv {*}$sv_files altera_up_avalon_video_vga_timing.v sprite_ROM.v CLOCK25_PLL_sim/CLOCK25_PLL.vo
#     +define+SIMULATION tells the compiler to activate the `ifdef SIMULATION
#     blocks in DE1_SoC.sv, so game_clk is driven by CLOCK_50 instead of
#     divided_clocks[15].  Without this flag, divided_clocks[15] never toggles
#     during a typical simulation run (it needs ~65,536 CLOCK_50 cycles to
#     tick once), so pos never updates and LEDR stays all-zero.
# Call vsim to invoke simulator
#     Make sure the last item on the line is the name of the testbench module
#     you want to execute.
vsim -voptargs="+acc" -t 1ps -lib work ${module}_tb -Lf altera_mf_ver -L altera_mf -L altera_lnsim
# Source the wave do file
#     This should be the file that sets up the signal window for the module you
#     are testing.
do ${module}_wave.do
# Make sure relevant windows are visible
view wave
view structure
view signals
# Run the simulation!
run -all
# vim: ft=tcl
