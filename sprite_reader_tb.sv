`timescale 1 ps / 1 ps

// sprite_reader_tb.sv
// Testbench for sprite_reader.
// Tests sprite coordinate to ROM address behavior through selected x/y values.

module sprite_reader_tb();

	logic       clk;
	logic [3:0] sprite_x;
	logic [4:0] sprite_y;
	logic       pixel_on;

	parameter CLOCK_PERIOD = 100;

	// Instantiate DUT
	sprite_reader dut (
		.clk      (clk),
		.sprite_x (sprite_x),
		.sprite_y (sprite_y),
		.pixel_on (pixel_on)
	);

	// Generate test clock.
	initial begin
		clk <= 1'b0;
		forever #(CLOCK_PERIOD / 2) clk <= ~clk;
	end  // initial

	initial begin
		// Initial values.
		sprite_x <= 4'd0;
		sprite_y <= 5'd0;
		repeat (2) @(posedge clk);

		// Test top-left sprite pixel.
		// Expected ROM address: 0 * 16 + 0 = 0.
		sprite_x <= 4'd0;
		sprite_y <= 5'd0;
		repeat (2) @(posedge clk);

		// Test next x position.
		// Expected ROM address: 0 * 16 + 1 = 1.
		sprite_x <= 4'd1;
		sprite_y <= 5'd0;
		repeat (2) @(posedge clk);

		// Test next row.
		// Expected ROM address: 1 * 16 + 0 = 16.
		sprite_x <= 4'd0;
		sprite_y <= 5'd1;
		repeat (2) @(posedge clk);

		// Test another point in row 1.
		// Expected ROM address: 1 * 16 + 15 = 31.
		sprite_x <= 4'd15;
		sprite_y <= 5'd1;
		repeat (2) @(posedge clk);

		// Test middle of sprite.
		// Expected ROM address: 12 * 16 + 8 = 200.
		sprite_x <= 4'd8;
		sprite_y <= 5'd12;
		repeat (2) @(posedge clk);

		// Test last valid pixel of 16-by-24 sprite.
		// Expected ROM address: 23 * 16 + 15 = 383.
		sprite_x <= 4'd15;
		sprite_y <= 5'd23;
		repeat (2) @(posedge clk);

		// Sweep several x values on the same row.
		// Expected ROM addresses: 80, 81, 82, 83, and 84.
		sprite_y <= 5'd5;
		sprite_x <= 4'd0;
		repeat (1) @(posedge clk);

		sprite_x <= 4'd1;
		repeat (1) @(posedge clk);

		sprite_x <= 4'd2;
		repeat (1) @(posedge clk);

		sprite_x <= 4'd3;
		repeat (1) @(posedge clk);

		sprite_x <= 4'd4;
		repeat (2) @(posedge clk);

		$stop;
	end  // initial

endmodule  // sprite_reader_tb