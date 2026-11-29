`timescale 1 ps / 1 ps

// blackjack_game_tb.sv
// Testbench for blackjack_game.
// Tests full game integration: reset, start, initial deal, hit, stand,
// game over, restart, multiple hits, and reset during operation.

module blackjack_game_tb();

	import blackjack_pkg::*;

	logic       clk;
	logic       reset;
	logic       start_pulse;
	logic       hit_pulse;
	logic       stand_pulse;

	logic [3:0] game_state;
	logic [2:0] player_count;
	logic [2:0] dealer_count;

	logic [5:0] player_card0;
	logic [5:0] player_card1;
	logic [5:0] player_card2;
	logic [5:0] player_card3;
	logic [5:0] player_card4;

	logic [5:0] dealer_card0;
	logic [5:0] dealer_card1;
	logic [5:0] dealer_card2;
	logic [5:0] dealer_card3;
	logic [5:0] dealer_card4;

	logic [5:0] player_score;
	logic [5:0] dealer_score;
	logic [1:0] result;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	blackjack_game dut (
		.clk          (clk),
		.reset        (reset),
		.start_pulse  (start_pulse),
		.hit_pulse    (hit_pulse),
		.stand_pulse  (stand_pulse),

		.game_state   (game_state),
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
		.result       (result)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial values.
		reset       <= 1'b1;
		start_pulse <= 1'b0;
		hit_pulse   <= 1'b0;
		stand_pulse <= 1'b0;

		// Test reset.
		// Expected: game_state = S_IDLE, counts = 0, scores = 0, cards = 63.
		repeat (3) @(posedge clk);
		reset <= 1'b0;
		repeat (1) @(posedge clk);

		// Start first game.
		// Expected: FSM leaves idle and begins initial deal.
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Wait through initial deal sequence.
		// Expected: player_count = 2, dealer_count = 2, game_state = S_PLAYER_TURN.
		repeat (6) @(posedge clk);

		// Test player hit.
		// Expected: FSM enters S_PLAYER_HIT and player_count increases by 1.
		hit_pulse <= 1'b1;
		@(posedge clk);
		hit_pulse <= 1'b0;

		// Expected: S_PLAYER_HIT deals one player card, then returns to player turn.
		repeat (3) @(posedge clk);

		// Test player stand.
		// Expected: FSM moves to dealer turn.
		stand_pulse <= 1'b1;
		@(posedge clk);
		stand_pulse <= 1'b0;

		// Dealer turn runs automatically until dealer is done or busts.
		// Expected: FSM eventually reaches S_RESULT and S_GAME_OVER.
		repeat (20) @(posedge clk);

		// Start second game from game over
		// Expected: game clears and repeats initial deal sequence
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Wait through second initial deal
		repeat (6) @(posedge clk);

		// Test multiple player hits
		// Expected: player_count increases until bust
		hit_pulse <= 1'b1;
		@(posedge clk);
		hit_pulse <= 1'b0;
		repeat (3) @(posedge clk);

		hit_pulse <= 1'b1;
		@(posedge clk);
		hit_pulse <= 1'b0;
		repeat (3) @(posedge clk);

		hit_pulse <= 1'b1;
		@(posedge clk);
		hit_pulse <= 1'b0;
		repeat (10) @(posedge clk);

		// Test reset during operation.
		// Expected: game returns to S_IDLE and clears all hands and scores.
		reset <= 1'b1;
		repeat (3) @(posedge clk);

		reset <= 1'b0;
		repeat (3) @(posedge clk);

		$stop;
	end  // initial

endmodule  // blackjack_game_tb