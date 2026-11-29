// blackjack_pkg holds shared state/result constants for the Blackjack project.
package blackjack_pkg;

    typedef enum logic [3:0] {
        S_IDLE        = 4'd0,
        S_DEAL_P1     = 4'd1,
        S_DEAL_D1     = 4'd2,
        S_DEAL_P2     = 4'd3,
        S_DEAL_D2     = 4'd4,
        S_PLAYER_TURN = 4'd5,
        S_PLAYER_HIT  = 4'd6,
        S_DEALER_TURN = 4'd7,
        S_DEALER_HIT  = 4'd8,
        S_RESULT      = 4'd9,
        S_GAME_OVER   = 4'd10
    } state_t;

    typedef enum logic [1:0] {
        R_NONE        = 2'd0,
        R_PLAYER_WIN  = 2'd1,
        R_DEALER_WIN  = 2'd2,
        R_TIE         = 2'd3
    } result_t;

endpackage  // blackjack_pkg
