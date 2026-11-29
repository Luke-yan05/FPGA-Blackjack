`timescale 1 ps / 1 ps

// sprite_ROM_tb.sv
// Testbench for sprite_ROM.
// Smoke test for ROM address input and one-bit q output.

module sprite_ROM_tb();

	logic       clk;
	logic [8:0] address;
	logic [0:0] q;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	sprite_ROM dut (
		.address (address),
		.clock   (clk),
		.q       (q)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial address.
		address <= 9'd0;
		repeat (3) @(posedge clk);

		// Test first ROM address.
		// Expected: q becomes a defined 0 or 1.
		address <= 9'd0;
		repeat (2) @(posedge clk);

		// Test next ROM address.
		address <= 9'd1;
		repeat (2) @(posedge clk);

		// Test first row last pixel.
		address <= 9'd15;
		repeat (2) @(posedge clk);

		// Test second row first pixel.
		address <= 9'd16;
		repeat (2) @(posedge clk);

		// Test middle ROM address.
		address <= 9'd100;
		repeat (2) @(posedge clk);

		// Test another middle ROM address.
		address <= 9'd200;
		repeat (2) @(posedge clk);

		// Test last valid ROM address.
		// ROM depth is 384, so valid addresses are 0 to 383.
		address <= 9'd383;
		repeat (2) @(posedge clk);

		// Sweep a few sequential addresses.
		// Expected: q remains defined and does not become X.
		address <= 9'd0;
		@(posedge clk);

		address <= 9'd1;
		@(posedge clk);

		address <= 9'd2;
		@(posedge clk);

		address <= 9'd3;
		@(posedge clk);

		address <= 9'd4;
		repeat (2) @(posedge clk);

		$stop;
	end  // initial

endmodule  // sprite_ROM_tb