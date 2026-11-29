`timescale 1 ps / 1 ps

// input_handler_tb.sv
// Testbench for input_handler.
// Tests reset switch, KEY0 reset, and one-cycle start/hit/stand pulses.

module input_handler_tb();

	logic       clk;
	logic       reset_switch;
	logic [3:0] key;
	logic       reset;
	logic       start_pulse;
	logic       hit_pulse;
	logic       stand_pulse;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	input_handler dut (
		.clk          (clk),
		.reset_switch (reset_switch),
		.key          (key),
		.reset        (reset),
		.start_pulse  (start_pulse),
		.hit_pulse    (hit_pulse),
		.stand_pulse  (stand_pulse)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial values. No key is pressed because KEY is active-low.
		reset_switch <= 1'b0;
		key          <= 4'b1111;

		repeat (2) @(posedge clk);

		// Test reset switch.
		// Expected: reset becomes 1 while reset_switch is 1.
		reset_switch <= 1'b1;
		repeat (2) @(posedge clk);

		reset_switch <= 1'b0;
		repeat (2) @(posedge clk);

		// Test KEY0 reset.
		// Expected: reset becomes 1 while KEY0 is pressed.
		key[0] <= 1'b0;
		repeat (2) @(posedge clk);

		key[0] <= 1'b1;
		repeat (2) @(posedge clk);

		// Test KEY3 start pulse.
		// Expected: start_pulse is high for one clock cycle.
		key[3] <= 1'b0;
		@(posedge clk);

		// Hold KEY3. start_pulse should not stay high.
		repeat (3) @(posedge clk);

		key[3] <= 1'b1;
		repeat (2) @(posedge clk);

		// Press KEY3 again. Expected: another one-cycle start pulse.
		key[3] <= 1'b0;
		@(posedge clk);

		key[3] <= 1'b1;
		repeat (2) @(posedge clk);

		// Test KEY1 hit pulse.
		// Expected: hit_pulse is high for one clock cycle.
		key[1] <= 1'b0;
		@(posedge clk);

		// Hold KEY1. hit_pulse should not stay high.
		repeat (3) @(posedge clk);

		key[1] <= 1'b1;
		repeat (2) @(posedge clk);

		// Test KEY2 stand pulse.
		// Expected: stand_pulse is high for one clock cycle.
		key[2] <= 1'b0;
		@(posedge clk);

		// Hold KEY2. stand_pulse should not stay high.
		repeat (3) @(posedge clk);

		key[2] <= 1'b1;
		repeat (2) @(posedge clk);

		// Test reset while a key is pressed.
		// Expected: reset becomes 1 and pulse outputs clear.
		key[3] <= 1'b0;
		@(posedge clk);

		reset_switch <= 1'b1;
		repeat (2) @(posedge clk);

		reset_switch <= 1'b0;
		key[3]       <= 1'b1;
		repeat (2) @(posedge clk);

		$stop;
	end  // initial

endmodule  // input_handler_tb