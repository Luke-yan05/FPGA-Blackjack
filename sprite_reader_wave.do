onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /sprite_reader_tb/CLOCK_PERIOD
add wave -noupdate /sprite_reader_tb/clk
add wave -noupdate -radix unsigned /sprite_reader_tb/sprite_x
add wave -noupdate -radix unsigned /sprite_reader_tb/sprite_y
add wave -noupdate /sprite_reader_tb/pixel_on
add wave -noupdate -radix unsigned /sprite_reader_tb/dut/rom/address
add wave -noupdate /sprite_reader_tb/dut/rom/sub_wire0
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {206 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {2048 ps}
