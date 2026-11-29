// blackjack_datapath stores Blackjack hands and computes scores.
//
// Inputs:
//   clk[0], reset[0]  - Clock and active-high reset.
//   clear_game[0]     - Clears all hand data and score/result registers.
//   deal_player[0]    - Stores new_card into next player slot.
//   deal_dealer[0]    - Stores new_card into next dealer slot.
//   set_result[0]     - Saves result based on current scores.
//   new_card[5:0]     - Candidate card ID from card_randomizer.
//
// Outputs:
//   player_count[2:0], dealer_count[2:0] - Card counts.
//   player_card*[5:0], dealer_card*[5:0] - Stored card IDs.
//   player_score[5:0], dealer_score[5:0] - Current scores with Ace adjustment.
//   result[1:0]       - 0 none, 1 player win, 2 dealer win, 3 tie.
//   player_bust[0]    - Player score > 21.
//   dealer_bust[0]    - Dealer score > 21.
//   dealer_done[0]    - Dealer score >= 17.
//   player_full[0]    - Player has five cards.
//   dealer_full[0]    - Dealer has five cards.
module blackjack_datapath (
    input  logic       clk,
    input  logic       reset,
    input  logic       clear_game,
    input  logic       deal_player,
    input  logic       deal_dealer,
    input  logic       set_result,
    input  logic [5:0] new_card,

    output logic [2:0] player_count,
    output logic [2:0] dealer_count,
    output logic [5:0] player_card0,
    output logic [5:0] player_card1,
    output logic [5:0] player_card2,
    output logic [5:0] player_card3,
    output logic [5:0] player_card4,
    output logic [5:0] dealer_card0,
    output logic [5:0] dealer_card1,
    output logic [5:0] dealer_card2,
    output logic [5:0] dealer_card3,
    output logic [5:0] dealer_card4,
    output logic [5:0] player_score,
    output logic [5:0] dealer_score,
    output logic [1:0] result,

    output logic       player_bust,
    output logic       dealer_bust,
    output logic       dealer_done,
    output logic       player_full,
    output logic       dealer_full
);

    import blackjack_pkg::*;

    logic [3:0] p_val0, p_val1, p_val2, p_val3, p_val4;
    logic [3:0] d_val0, d_val1, d_val2, d_val3, d_val4;
    logic       p_ace0, p_ace1, p_ace2, p_ace3, p_ace4;
    logic       d_ace0, d_ace1, d_ace2, d_ace3, d_ace4;

    logic [5:0] player_raw_score;
    logic [5:0] dealer_raw_score;
    logic [2:0] player_ace_count;
    logic [2:0] dealer_ace_count;

    // Convert each stored card into score value and Ace status.
    card_score_value p0 (.card_id(player_card0), .value(p_val0), .is_ace(p_ace0));
    card_score_value p1 (.card_id(player_card1), .value(p_val1), .is_ace(p_ace1));
    card_score_value p2 (.card_id(player_card2), .value(p_val2), .is_ace(p_ace2));
    card_score_value p3 (.card_id(player_card3), .value(p_val3), .is_ace(p_ace3));
    card_score_value p4 (.card_id(player_card4), .value(p_val4), .is_ace(p_ace4));

    card_score_value d0 (.card_id(dealer_card0), .value(d_val0), .is_ace(d_ace0));
    card_score_value d1 (.card_id(dealer_card1), .value(d_val1), .is_ace(d_ace1));
    card_score_value d2 (.card_id(dealer_card2), .value(d_val2), .is_ace(d_ace2));
    card_score_value d3 (.card_id(dealer_card3), .value(d_val3), .is_ace(d_ace3));
    card_score_value d4 (.card_id(dealer_card4), .value(d_val4), .is_ace(d_ace4));

    // Register card IDs and counts.
    always_ff @(posedge clk) begin
        if (reset || clear_game) begin
            player_count <= 3'd0;
            dealer_count <= 3'd0;

            player_card0 <= 6'd63;
            player_card1 <= 6'd63;
            player_card2 <= 6'd63;
            player_card3 <= 6'd63;
            player_card4 <= 6'd63;

            dealer_card0 <= 6'd63;
            dealer_card1 <= 6'd63;
            dealer_card2 <= 6'd63;
            dealer_card3 <= 6'd63;
            dealer_card4 <= 6'd63;

            result <= R_NONE;
        end
        else begin
            if (deal_player && !player_full) begin
                case (player_count)
                    3'd0: player_card0 <= new_card;
                    3'd1: player_card1 <= new_card;
                    3'd2: player_card2 <= new_card;
                    3'd3: player_card3 <= new_card;
                    3'd4: player_card4 <= new_card;
                    default: player_card4 <= player_card4;
                endcase

                player_count <= player_count + 3'd1;
            end

            if (deal_dealer && !dealer_full) begin
                case (dealer_count)
                    3'd0: dealer_card0 <= new_card;
                    3'd1: dealer_card1 <= new_card;
                    3'd2: dealer_card2 <= new_card;
                    3'd3: dealer_card3 <= new_card;
                    3'd4: dealer_card4 <= new_card;
                    default: dealer_card4 <= dealer_card4;
                endcase

                dealer_count <= dealer_count + 3'd1;
            end

            if (set_result) begin
                if (player_bust)
                    result <= R_DEALER_WIN;
                else if (dealer_bust)
                    result <= R_PLAYER_WIN;
                else if (player_score > dealer_score)
                    result <= R_PLAYER_WIN;
                else if (dealer_score > player_score)
                    result <= R_DEALER_WIN;
                else
                    result <= R_TIE;
            end
        end
    end  // always_ff

    // Compute raw scores. Empty slots use card_id 63, which has value 0.
    always_comb begin
        player_raw_score = p_val0 + p_val1 + p_val2 + p_val3 + p_val4;
        dealer_raw_score = d_val0 + d_val1 + d_val2 + d_val3 + d_val4;

        player_ace_count = p_ace0 + p_ace1 + p_ace2 + p_ace3 + p_ace4;
        dealer_ace_count = d_ace0 + d_ace1 + d_ace2 + d_ace3 + d_ace4;

        player_score = player_raw_score;
        dealer_score = dealer_raw_score;

        if ((player_score > 6'd21) && (player_ace_count >= 3'd1))
            player_score = player_score - 6'd10;
        if ((player_score > 6'd21) && (player_ace_count >= 3'd2))
            player_score = player_score - 6'd10;
        if ((player_score > 6'd21) && (player_ace_count >= 3'd3))
            player_score = player_score - 6'd10;
        if ((player_score > 6'd21) && (player_ace_count >= 3'd4))
            player_score = player_score - 6'd10;
        if ((player_score > 6'd21) && (player_ace_count >= 3'd5))
            player_score = player_score - 6'd10;

        if ((dealer_score > 6'd21) && (dealer_ace_count >= 3'd1))
            dealer_score = dealer_score - 6'd10;
        if ((dealer_score > 6'd21) && (dealer_ace_count >= 3'd2))
            dealer_score = dealer_score - 6'd10;
        if ((dealer_score > 6'd21) && (dealer_ace_count >= 3'd3))
            dealer_score = dealer_score - 6'd10;
        if ((dealer_score > 6'd21) && (dealer_ace_count >= 3'd4))
            dealer_score = dealer_score - 6'd10;
        if ((dealer_score > 6'd21) && (dealer_ace_count >= 3'd5))
            dealer_score = dealer_score - 6'd10;
    end  // always_comb

    // Create status signals for the controller.
    assign player_bust = (player_score > 6'd21);
    assign dealer_bust = (dealer_score > 6'd21);
    assign dealer_done = (dealer_score >= 6'd17);
    assign player_full = (player_count >= 3'd5);
    assign dealer_full = (dealer_count >= 3'd5);

endmodule  // blackjack_datapath
