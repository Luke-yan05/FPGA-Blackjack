onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /blackjack_datapath_tb/CLOCK_PERIOD
add wave -noupdate /blackjack_datapath_tb/clk
add wave -noupdate /blackjack_datapath_tb/reset
add wave -noupdate /blackjack_datapath_tb/clear_game
add wave -noupdate /blackjack_datapath_tb/deal_player
add wave -noupdate /blackjack_datapath_tb/deal_dealer
add wave -noupdate /blackjack_datapath_tb/set_result
add wave -noupdate /blackjack_datapath_tb/new_card
add wave -noupdate /blackjack_datapath_tb/player_count
add wave -noupdate /blackjack_datapath_tb/dealer_count
add wave -noupdate /blackjack_datapath_tb/player_card0
add wave -noupdate /blackjack_datapath_tb/player_card1
add wave -noupdate /blackjack_datapath_tb/player_card2
add wave -noupdate /blackjack_datapath_tb/player_card3
add wave -noupdate /blackjack_datapath_tb/player_card4
add wave -noupdate /blackjack_datapath_tb/dealer_card0
add wave -noupdate /blackjack_datapath_tb/dealer_card1
add wave -noupdate /blackjack_datapath_tb/dealer_card2
add wave -noupdate /blackjack_datapath_tb/dealer_card3
add wave -noupdate /blackjack_datapath_tb/dealer_card4
add wave -noupdate /blackjack_datapath_tb/player_score
add wave -noupdate /blackjack_datapath_tb/dealer_score
add wave -noupdate /blackjack_datapath_tb/result
add wave -noupdate /blackjack_datapath_tb/player_bust
add wave -noupdate /blackjack_datapath_tb/dealer_bust
add wave -noupdate /blackjack_datapath_tb/dealer_done
add wave -noupdate /blackjack_datapath_tb/player_full
add wave -noupdate /blackjack_datapath_tb/dealer_full
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {90 ps} 0}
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
