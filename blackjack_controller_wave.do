onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /blackjack_controller_tb/CLOCK_PERIOD
add wave -noupdate /blackjack_controller_tb/clk
add wave -noupdate /blackjack_controller_tb/reset
add wave -noupdate /blackjack_controller_tb/start_pulse
add wave -noupdate /blackjack_controller_tb/hit_pulse
add wave -noupdate /blackjack_controller_tb/stand_pulse
add wave -noupdate /blackjack_controller_tb/player_bust
add wave -noupdate /blackjack_controller_tb/dealer_bust
add wave -noupdate /blackjack_controller_tb/dealer_done
add wave -noupdate /blackjack_controller_tb/player_full
add wave -noupdate /blackjack_controller_tb/dealer_full
add wave -noupdate /blackjack_controller_tb/clear_game
add wave -noupdate /blackjack_controller_tb/deal_player
add wave -noupdate /blackjack_controller_tb/deal_dealer
add wave -noupdate /blackjack_controller_tb/set_result
add wave -noupdate /blackjack_controller_tb/game_state
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {87 ps} 0}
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
WaveRestoreZoom {0 ps} {1 ns}
