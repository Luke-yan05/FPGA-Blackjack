// blackjack_game is the top-level game logic wrapper.
// It connects the Blackjack controller, datapath, and card randomizer.
//
// Inputs:
//   clk[0]          - 50 MHz clock.
//   reset[0]        - Active-high synchronous reset.
//   start_pulse[0]  - User starts a new round.
//   hit_pulse[0]    - User requests one player card.
//   stand_pulse[0]  - User ends player turn.
//
// Outputs:
//   game_state[3:0]   - Current FSM state for VGA/debug.
//   player_count[2:0] - Number of player cards stored.
//   dealer_count[2:0] - Number of dealer cards stored.
//   player_card*[5:0] - Stored player card IDs.
//   dealer_card*[5:0] - Stored dealer card IDs.
//   player_score[5:0] - Current player Blackjack score.
//   dealer_score[5:0] - Current dealer Blackjack score.
//   result[1:0]       - 0 none, 1 player win, 2 dealer win, 3 tie.
module blackjack_game (
    input  logic       clk,
    input  logic       reset,
    input  logic       start_pulse,
    input  logic       hit_pulse,
    input  logic       stand_pulse,

    output logic [3:0] game_state,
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
    output logic [1:0] result
);

    logic clear_game;
    logic deal_player;
    logic deal_dealer;
    logic set_result;

    logic [5:0] random_card;

    logic player_bust;
    logic dealer_bust;
    logic dealer_done;
    logic player_full;
    logic dealer_full;

    // Generate a new candidate card every clock cycle.
    card_randomizer randomizer (
        .clk(clk),
        .reset(reset),
        .card_id(random_card)
    );

    // Control FSM determines when cards are dealt and when result is saved.
    blackjack_controller control (
        .clk(clk),
        .reset(reset),
        .start_pulse(start_pulse),
        .hit_pulse(hit_pulse),
        .stand_pulse(stand_pulse),
        .player_bust(player_bust),
        .dealer_bust(dealer_bust),
        .dealer_done(dealer_done),
        .player_full(player_full),
        .dealer_full(dealer_full),
        .clear_game(clear_game),
        .deal_player(deal_player),
        .deal_dealer(deal_dealer),
        .set_result(set_result),
        .game_state(game_state)
    );

    // Datapath stores cards, computes scores, and creates status flags.
    blackjack_datapath datapath (
        .clk(clk),
        .reset(reset),
        .clear_game(clear_game),
        .deal_player(deal_player),
        .deal_dealer(deal_dealer),
        .set_result(set_result),
        .new_card(random_card),
        .player_count(player_count),
        .dealer_count(dealer_count),
        .player_card0(player_card0),
        .player_card1(player_card1),
        .player_card2(player_card2),
        .player_card3(player_card3),
        .player_card4(player_card4),
        .dealer_card0(dealer_card0),
        .dealer_card1(dealer_card1),
        .dealer_card2(dealer_card2),
        .dealer_card3(dealer_card3),
        .dealer_card4(dealer_card4),
        .player_score(player_score),
        .dealer_score(dealer_score),
        .result(result),
        .player_bust(player_bust),
        .dealer_bust(dealer_bust),
        .dealer_done(dealer_done),
        .player_full(player_full),
        .dealer_full(dealer_full)
    );

endmodule  // blackjack_game
