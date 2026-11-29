`timescale 1 ps / 1 ps

// blackjack_datapath_tb.sv
// Testbench for blackjack_datapath.
// Tests card storage, scores, Ace adjustment, bust, tie, result, and full hand.

module blackjack_datapath_tb();

	import blackjack_pkg::*;

	logic       clk;
	logic       reset;
	logic       clear_game;
	logic       deal_player;
	logic       deal_dealer;
	logic       set_result;
	logic [5:0] new_card;

	logic [2:0] player_count;
	logic [2:0] dealer_count;
	logic [5:0] player_card0, player_card1, player_card2, player_card3, player_card4;
	logic [5:0] dealer_card0, dealer_card1, dealer_card2, dealer_card3, dealer_card4;
	logic [5:0] player_score;
	logic [5:0] dealer_score;
	logic [1:0] result;

	logic       player_bust;
	logic       dealer_bust;
	logic       dealer_done;
	logic       player_full;
	logic       dealer_full;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	blackjack_datapath dut (
		.clk          (clk),
		.reset        (reset),
		.clear_game   (clear_game),
		.deal_player  (deal_player),
		.deal_dealer  (deal_dealer),
		.set_result   (set_result),
		.new_card     (new_card),

		.player_count (player_count),
		.dealer_count (dealer_count),

		.player_card0 (player_card0),
		.player_card1 (player_card1),
		.player_card2 (player_card2),
		.player_card3 (player_card3),
		.player_card4 (player_card4),

		.dealer_card0 (dealer_card0),
		.dealer_card1 (dealer_card1),
		.dealer_card2 (dealer_card2),
		.dealer_card3 (dealer_card3),
		.dealer_card4 (dealer_card4),

		.player_score (player_score),
		.dealer_score (dealer_score),
		.result       (result),

		.player_bust  (player_bust),
		.dealer_bust  (dealer_bust),
		.dealer_done  (dealer_done),
		.player_full  (player_full),
		.dealer_full  (dealer_full)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial values.
		reset       <= 1'b1;
		clear_game  <= 1'b0;
		deal_player <= 1'b0;
		deal_dealer <= 1'b0;
		set_result  <= 1'b0;
		new_card    <= 6'd63;

		// Test reset.
		// Expected: counts and scores are 0, all card slots are 63.
		repeat (2) @(posedge clk);
		reset <= 1'b0;
		repeat (1) @(posedge clk);

		// Test normal player/dealer score case.
		// Player: 9 + King = 19.
		new_card    <= 6'd8;    // 9
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd12;
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		// Dealer: 10 + 7 = 17.
		// Expected: dealer_done becomes 1.
		new_card    <= 6'd9;      // 10
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd6; // 7
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		// Test result: player 19 vs dealer 17.
		// Expected: result = R_PLAYER_WIN.
		set_result <= 1'b1;
		@(posedge clk);
		set_result <= 1'b0;
		repeat (1) @(posedge clk);

		// Clear game before next case.
		clear_game <= 1'b1;
		@(posedge clk);
		clear_game <= 1'b0;
		repeat (1) @(posedge clk);

		// Test Ace adjustment.
		// Ace + 9 + King = 30 before adjustment, 20 after adjustment.
		new_card    <= 6'd0;   // Ace
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd8; // 9
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd12;  // K
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (2) @(posedge clk);

		// Clear game before next case.
		clear_game <= 1'b1;
		@(posedge clk);
		clear_game <= 1'b0;
		repeat (1) @(posedge clk);

		// Test player bust.
		// Player: King + Queen + 5 = 25.
		new_card    <= 6'd12;  // K
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd11;// Q
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd4;// 5
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (2) @(posedge clk);

		// Expected: player_bust = 1 and result = R_DEALER_WIN.
		set_result <= 1'b1;
		@(posedge clk);
		set_result <= 1'b0;
		repeat (1) @(posedge clk);

		// Clear game before next case.
		clear_game <= 1'b1;
		@(posedge clk);
		clear_game <= 1'b0;
		repeat (1) @(posedge clk);

		// Test dealer bust.
		// Dealer: King + Queen + 5 = 25.
		new_card    <= 6'd12;// K
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd11;// Queen
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd4; // 5
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (2) @(posedge clk);

		// Expected: dealer_bust = 1 and result = R_PLAYER_WIN.
		set_result <= 1'b1;
		@(posedge clk);
		set_result <= 1'b0;
		repeat (1) @(posedge clk);

		// Clear game before next case.
		clear_game <= 1'b1;
		@(posedge clk);
		clear_game <= 1'b0;
		repeat (1) @(posedge clk);

		// Test tie case.
		// Player: 10 + 7 = 17.
		// Dealer: King + 7 = 17.
		new_card    <= 6'd9; //T
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd6;// 7
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd12;//13, k
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd6;// 7
		deal_dealer <= 1'b1;
		@(posedge clk);
		deal_dealer <= 1'b0;
		repeat (1) @(posedge clk);

		// Expected: result = R_TIE.
		set_result <= 1'b1;
		@(posedge clk);
		set_result <= 1'b0;
		repeat (1) @(posedge clk);

		// Clear game before next case.
		clear_game <= 1'b1;
		@(posedge clk);
		clear_game <= 1'b0;
		repeat (1) @(posedge clk);

		// Test player full hand.
		// Player: 2 + 3 + 4 + 5 + 6 = 20.
		new_card    <= 6'd1;// 2
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd2;// 3
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd3;// 4
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd4;// 5
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		new_card    <= 6'd5;// 6
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (1) @(posedge clk);

		// Try to deal sixth card.
		// Expected: player_count stays 5 and player_full stay 1.
		new_card    <= 6'd6;// 7
		deal_player <= 1'b1;
		@(posedge clk);
		deal_player <= 1'b0;
		repeat (2) @(posedge clk);

		$stop;
	end  // initial

endmodule  // blackjack_datapath_tb