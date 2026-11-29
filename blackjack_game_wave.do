onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /blackjack_game_tb/CLOCK_PERIOD
add wave -noupdate /blackjack_game_tb/clk
add wave -noupdate /blackjack_game_tb/reset
add wave -noupdate /blackjack_game_tb/start_pulse
add wave -noupdate /blackjack_game_tb/hit_pulse
add wave -noupdate /blackjack_game_tb/stand_pulse
add wave -noupdate -radix unsigned /blackjack_game_tb/game_state
add wave -noupdate -radix unsigned /blackjack_game_tb/player_count
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_count
add wave -noupdate -radix unsigned /blackjack_game_tb/player_card0
add wave -noupdate -radix unsigned /blackjack_game_tb/player_card1
add wave -noupdate -radix unsigned /blackjack_game_tb/player_card2
add wave -noupdate -radix unsigned /blackjack_game_tb/player_card3
add wave -noupdate -radix unsigned /blackjack_game_tb/player_card4
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_card0
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_card1
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_card2
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_card3
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_card4
add wave -noupdate -radix unsigned /blackjack_game_tb/player_score
add wave -noupdate -radix unsigned /blackjack_game_tb/dealer_score
add wave -noupdate /blackjack_game_tb/result
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {118 ps} 0}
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
