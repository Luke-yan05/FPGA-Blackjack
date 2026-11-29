// blackjack_controller implements the Blackjack control FSM.
//
// Inputs:
//   clk[0], reset[0]      - Clock and active-high reset.
//   start_pulse[0]        - Start a new round.
//   hit_pulse[0]          - Player chooses hit.
//   stand_pulse[0]        - Player chooses stand.
//   player_bust[0]        - Player score > 21.
//   dealer_bust[0]        - Dealer score > 21.
//   dealer_done[0]        - Dealer score >= 17.
//   player_full[0]        - Player hand has max stored cards.
//   dealer_full[0]        - Dealer hand has max stored cards.
//
// Outputs:
//   clear_game[0]         - Clears datapath for new round.
//   deal_player[0]        - Adds one card to player hand.
//   deal_dealer[0]        - Adds one card to dealer hand.
//   set_result[0]         - Saves current round result.
//   game_state[3:0]       - Current state value.
module blackjack_controller (
    input  logic       clk,
    input  logic       reset,
    input  logic       start_pulse,
    input  logic       hit_pulse,
    input  logic       stand_pulse,
    input  logic       player_bust,
    input  logic       dealer_bust,
    input  logic       dealer_done,
    input  logic       player_full,
    input  logic       dealer_full,

    output logic       clear_game,
    output logic       deal_player,
    output logic       deal_dealer,
    output logic       set_result,
    output logic [3:0] game_state
);

    import blackjack_pkg::*;

    state_t ps, ns;

    assign game_state = ps;

    // State register.
    always_ff @(posedge clk) begin
        if (reset)
            ps <= S_IDLE;
        else
            ps <= ns;
    end  // always_ff

    // Next-state logic.
    always_comb begin
        ns = ps;

        case (ps)
            S_IDLE:
                if (start_pulse)
                    ns = S_DEAL_P1;

            S_DEAL_P1:
                ns = S_DEAL_D1;

            S_DEAL_D1:
                ns = S_DEAL_P2;

            S_DEAL_P2:
                ns = S_DEAL_D2;

            S_DEAL_D2:
                ns = S_PLAYER_TURN;

            S_PLAYER_TURN:
                if (player_bust || player_full)
                    ns = S_RESULT;
                else if (hit_pulse)
                    ns = S_PLAYER_HIT;
                else if (stand_pulse)
                    ns = S_DEALER_TURN;

            S_PLAYER_HIT:
                ns = S_PLAYER_TURN;

            S_DEALER_TURN:
                if (dealer_bust || dealer_done || dealer_full)
                    ns = S_RESULT;
                else
                    ns = S_DEALER_HIT;

            S_DEALER_HIT:
                ns = S_DEALER_TURN;

            S_RESULT:
                ns = S_GAME_OVER;

            S_GAME_OVER:
                if (start_pulse)
                    ns = S_DEAL_P1;

            default:
                ns = S_IDLE;
        endcase
    end  // always_comb

    // Moore-style control outputs.
    always_comb begin
        clear_game  = 1'b0;
        deal_player = 1'b0;
        deal_dealer = 1'b0;
        set_result  = 1'b0;

        case (ps)
            S_IDLE:
                clear_game = start_pulse;

            S_GAME_OVER:
                clear_game = start_pulse;

            S_DEAL_P1,
            S_DEAL_P2,
            S_PLAYER_HIT:
                deal_player = 1'b1;

            S_DEAL_D1,
            S_DEAL_D2,
            S_DEALER_HIT:
                deal_dealer = 1'b1;

            S_RESULT:
                set_result = 1'b1;

            default: begin
                clear_game  = 1'b0;
                deal_player = 1'b0;
                deal_dealer = 1'b0;
                set_result  = 1'b0;
            end
        endcase
    end  // always_comb

endmodule  // blackjack_controller
