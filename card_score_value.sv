// card_score_value converts a card ID into Blackjack score information.
//
// Inputs:
//   card_id[5:0] - Card ID:
//                  0-12 spades, 13-25 hearts, 26-38 diamonds, 39-51 clubs.
//                  63 is used as an empty slot.
//
// Outputs:
//   value[3:0]   - Blackjack value: Ace = 11, face card = 10, empty = 0.
//   is_ace[0]    - 1 when card is an Ace.
module card_score_value (
    input  logic [5:0] card_id,
    output logic [3:0] value,
    output logic       is_ace
);

    logic [3:0] rank;
    logic [5:0] rank_wide;

    // Determine rank from card_id modulo 13 without using the % operator.
    always_comb begin
        if (card_id < 6'd13)
            rank_wide = card_id + 6'd1;
        else if (card_id < 6'd26)
            rank_wide = card_id - 6'd13 + 6'd1;
        else if (card_id < 6'd39)
            rank_wide = card_id - 6'd26 + 6'd1;
        else if (card_id < 6'd52)
            rank_wide = card_id - 6'd39 + 6'd1;
        else
            rank_wide = 6'd0;

        rank = rank_wide[3:0];
    end  // always_comb

    // Convert rank to Blackjack value.
    always_comb begin
        is_ace = 1'b0;
        value  = 4'd0;

        if (rank == 4'd1) begin
            is_ace = 1'b1;
            value  = 4'd11;
        end
        else if (rank >= 4'd10)
            value = 4'd10;
        else
            value = rank;
    end  // always_comb

endmodule  // card_score_value
