`timescale 1 ps / 1 ps

// blackjack_controller_tb.sv
// Testbench for blackjack_controller.
// Tests reset, start, initial deal, hit, stand, dealer turn, result, and restart.

module blackjack_controller_tb();

	import blackjack_pkg::*;

	logic       clk;
	logic       reset;
	logic       start_pulse;
	logic       hit_pulse;
	logic       stand_pulse;
	logic       player_bust;
	logic       dealer_bust;
	logic       dealer_done;
	logic       player_full;
	logic       dealer_full;

	logic       clear_game;
	logic       deal_player;
	logic       deal_dealer;
	logic       set_result;
	logic [3:0] game_state;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	blackjack_controller dut (
		.clk          (clk),
		.reset        (reset),
		.start_pulse  (start_pulse),
		.hit_pulse    (hit_pulse),
		.stand_pulse  (stand_pulse),
		.player_bust  (player_bust),
		.dealer_bust  (dealer_bust),
		.dealer_done  (dealer_done),
		.player_full  (player_full),
		.dealer_full  (dealer_full),
		.clear_game   (clear_game),
		.deal_player  (deal_player),
		.deal_dealer  (deal_dealer),
		.set_result   (set_result),
		.game_state   (game_state)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial values.
		reset        <= 1'b1;
		start_pulse  <= 1'b0;
		hit_pulse    <= 1'b0;
		stand_pulse  <= 1'b0;
		player_bust  <= 1'b0;
		dealer_bust  <= 1'b0;
		dealer_done  <= 1'b0;
		player_full  <= 1'b0;
		dealer_full  <= 1'b0;

		// Test reset.
		// Expected: controller starts in S_IDLE.
		repeat (2) @(posedge clk);
		reset <= 1'b0;
		@(posedge clk);

		// Test start from idle.
		// Expected: FSM begins the initial deal sequence.
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Test initial deal sequence:
		// S_DEAL_P1 -> S_DEAL_D1 -> S_DEAL_P2 -> S_DEAL_D2 -> S_PLAYER_TURN.
		// Expected: deal_player is high in player deal states, deal_dealer is high in dealer deal states.
		repeat (5) @(posedge clk);

		// Test player hit from player turn.
		// Expected: FSM enters S_PLAYER_HIT and asserts deal_player for one clock.
		hit_pulse <= 1'b1;
		@(posedge clk);
		hit_pulse <= 1'b0;

		// Expected: FSM returns from S_PLAYER_HIT to S_PLAYER_TURN.
		repeat (2) @(posedge clk);

		// Test player bust path.
		// Expected: FSM moves to S_RESULT, then S_GAME_OVER.
		player_bust <= 1'b1;
		@(posedge clk);
		player_bust <= 1'b0;

		repeat (2) @(posedge clk);

		// Restart from game over.
		// Expected: FSM clears game and starts a new initial deal sequence.
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Wait until player turn again.
		repeat (5) @(posedge clk);

		// Test player stand path.
		// Expected: FSM moves from S_PLAYER_TURN to S_DEALER_TURN.
		stand_pulse <= 1'b1;
		@(posedge clk);
		stand_pulse <= 1'b0;

		// Dealer should enter dealer turn.
		@(posedge clk);

		// Test dealer needs card.
		// Expected: S_DEALER_TURN -> S_DEALER_HIT -> S_DEALER_TURN.
		repeat (3) @(posedge clk);

		// Test dealer done path.
		// Expected: FSM moves to S_RESULT, then S_GAME_OVER.
		dealer_done <= 1'b1;
		@(posedge clk);
		dealer_done <= 1'b0;

		repeat (2) @(posedge clk);

		// Restart again.
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Wait until player turn again.
		repeat (5) @(posedge clk);

		// Test player full path.
		// Expected: FSM moves to S_RESULT, then S_GAME_OVER.
		player_full <= 1'b1;
		@(posedge clk);
		player_full <= 1'b0;

		repeat (2) @(posedge clk);

		// Restart again.
		start_pulse <= 1'b1;
		@(posedge clk);
		start_pulse <= 1'b0;

		// Wait until player turn again.
		repeat (5) @(posedge clk);

		// Go to dealer turn.
		stand_pulse <= 1'b1;
		@(posedge clk);
		stand_pulse <= 1'b0;
		@(posedge clk);

		// Test dealer bust path.
		// Expected: FSM moves to S_RESULT, then S_GAME_OVER.
		dealer_bust <= 1'b1;
		@(posedge clk);
		dealer_bust <= 1'b0;

		repeat (2) @(posedge clk);

		$stop;
	end  // initial

endmodule  // blackjack_controller_tb