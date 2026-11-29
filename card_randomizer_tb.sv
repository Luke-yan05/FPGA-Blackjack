`timescale 1 ps / 1 ps


// card_randomizer_tb.sv
// Testbench for card_randomizer.
// Tests reset behavior, changing card_id output, and valid card range in the waveform.
module card_randomizer_tb();

	logic       clk;
	logic       reset;
	logic [5:0] card_id;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	card_randomizer dut (
		.clk     (clk),
		.reset   (reset),
		.card_id (card_id)
	);

	// Clock generation
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end

	initial begin
		// Initial values
		reset <= 1'b1;

		// Hold reset for a few cycles
		repeat (3) @(posedge clk);

		// Release reset
		reset <= 1'b0;
		repeat (1) @(posedge clk);

		// Test that card_id stays in valid card range
		repeat (30) begin
			@(posedge clk);

		// Observe card_id for several cycles.
		// Expected: card_id changes and stays in the valid range 0 to 51.
		repeat (30) @(posedge clk);
	  end

	  // Reset again to check seed behavior
	  reset <= 1'b1;
		repeat (2) @(posedge clk);

	  reset <= 1'b0;
		repeat (10) @(posedge clk);

	  $stop;
	end

endmodule  // card_randomizer_tb