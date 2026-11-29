`timescale 1 ps / 1 ps

// DE1_SoC_tb.sv
// Top-level smoke test for DE1_SoC.
// Tests board reset, active-low key inputs, LED debug output, and basic game wiring.

module DE1_SoC_tb();

	logic        CLOCK_50;
	logic [9:0]  SW;
	logic [3:0]  KEY;

	logic [6:0]  HEX0;
	logic [6:0]  HEX1;
	logic [6:0]  HEX2;
	logic [6:0]  HEX3;
	logic [6:0]  HEX4;
	logic [6:0]  HEX5;
	logic [9:0]  LEDR;

	logic [7:0]  VGA_R;
	logic [7:0]  VGA_G;
	logic [7:0]  VGA_B;
	logic        VGA_CLK;
	logic        VGA_HS;
	logic        VGA_VS;
	logic        VGA_BLANK_N;
	logic        VGA_SYNC_N;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	DE1_SoC dut (
		.CLOCK_50    (CLOCK_50),
		.SW          (SW),
		.KEY         (KEY),

		.HEX0        (HEX0),
		.HEX1        (HEX1),
		.HEX2        (HEX2),
		.HEX3        (HEX3),
		.HEX4        (HEX4),
		.HEX5        (HEX5),
		.LEDR        (LEDR),

		.VGA_R       (VGA_R),
		.VGA_G       (VGA_G),
		.VGA_B       (VGA_B),
		.VGA_CLK     (VGA_CLK),
		.VGA_HS      (VGA_HS),
		.VGA_VS      (VGA_VS),
		.VGA_BLANK_N (VGA_BLANK_N),
		.VGA_SYNC_N  (VGA_SYNC_N)
	);

	// Generate board clock.
	initial begin
		CLOCK_50 <= 1'b0;
		forever #(CLOCK_PERIOD / 2) CLOCK_50 <= ~CLOCK_50;
	end  // initial

	initial begin
		// Initial board input values.
		SW  <= 10'b0000000000;
		KEY <= 4'b1111;            // No key pressed, active-low.

		repeat (2) @(posedge CLOCK_50);

		// Test SW9 reset.
		// Expected: LEDR clears and game returns to idle.
		SW[9] <= 1'b1;
		repeat (3) @(posedge CLOCK_50);

		SW[9] <= 1'b0;
		repeat (3) @(posedge CLOCK_50);

		// Test KEY0 reset.
		// Expected: reset is active while KEY0 is pressed.
		KEY[0] <= 1'b0;
		repeat (3) @(posedge CLOCK_50);

		KEY[0] <= 1'b1;
		repeat (3) @(posedge CLOCK_50);

		// Test KEY3 start.
		// Expected: LEDR[0] pulses and LEDR[6:3] moves through game states.
		KEY[3] <= 1'b0;
		@(posedge CLOCK_50);

		// Hold KEY3. Start pulse should not stay high.
		repeat (3) @(posedge CLOCK_50);

		KEY[3] <= 1'b1;
		repeat (8) @(posedge CLOCK_50);

		// Test KEY1 hit.
		// Expected: LEDR[1] pulses and player count may increase.
		KEY[1] <= 1'b0;
		@(posedge CLOCK_50);

		repeat (3) @(posedge CLOCK_50);

		KEY[1] <= 1'b1;
		repeat (6) @(posedge CLOCK_50);

		// Test KEY2 stand.
		// Expected: LEDR[2] pulses and game moves to dealer/result states.
		KEY[2] <= 1'b0;
		@(posedge CLOCK_50);

		repeat (3) @(posedge CLOCK_50);

		KEY[2] <= 1'b1;
		repeat (25) @(posedge CLOCK_50);

		// Restart game after game over.
		// Expected: game clears and starts a new round.
		KEY[3] <= 1'b0;
		@(posedge CLOCK_50);

		repeat (3) @(posedge CLOCK_50);

		KEY[3] <= 1'b1;
		repeat (10) @(posedge CLOCK_50);

		// Test reset during game.
		// Expected: LEDR returns to zero and game state returns to idle.
		SW[9] <= 1'b1;
		repeat (3) @(posedge CLOCK_50);

		SW[9] <= 1'b0;
		repeat (5) @(posedge CLOCK_50);

		$stop;
	end  // initial

endmodule  // DE1_SoC_tb