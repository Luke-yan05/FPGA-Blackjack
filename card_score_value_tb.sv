`timescale 1 ps / 1 ps


// card_score_value_tb.sv
// Testbench for card_score_value.
// Tests empty card, Ace, number cards, face cards, suit offset, and invalid card IDs.
module card_score_value_tb();

	logic [5:0] card_id;
	logic [3:0] value;
	logic       is_ace;
	
	// Instantiate DUT
	card_score_value dut (
		.card_id (card_id),
		.value   (value),
		.is_ace  (is_ace)
	);

	initial begin
		// Initial value
		card_id = 6'd63;
		#10;

		// Test empty card slot
		card_id = 6'd63;
		#10;

		// Test Ace: card_id 0 -> rank 1
		card_id = 6'd0;
		#10;

		// Test number card: card_id 1 -> rank 2
		card_id = 6'd1;
		#10;

		// Test number card: card_id 8 -> rank 9
		card_id = 6'd8;
		#10;

		// Test 10 card: card_id 9 -> rank 10
		card_id = 6'd9;
		#10;

		// Test Jack: card_id 10 -> rank 11
		card_id = 6'd10;
		#10;

		// Test Queen: card_id 11 -> rank 12
		card_id = 6'd11;
		#10;

		// Test King: card_id 12 -> rank 13
		card_id = 6'd12;
		#10;

		// Test Ace in second suit: card_id 13 -> rank 1
		card_id = 6'd13;
		#10;

		// Test King in second suit: card_id 25 -> rank 13
		card_id = 6'd25;
		#10;

		// Test Ace in last suit: card_id 39 -> rank 1
		card_id = 6'd39;
		#10;

		// Test last valid card: card_id 51 -> rank 13
		card_id = 6'd51;
		#10;

		// Test invalid card ID other than 63
		card_id = 6'd52;
		#10;

		$stop;
	end // initial

endmodule  // card_score_value_tb