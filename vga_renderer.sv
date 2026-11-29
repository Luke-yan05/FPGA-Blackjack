// vga_renderer draws a clean, readable Blackjack screen from game state data.
//
// Inputs:
//   clk[0], reset[0]      - Clock/reset.
//   x[9:0], y[8:0]        - Current pixel coordinate from video_driver.
//   game_state[3:0]       - Current FSM state.
//   player_count[2:0]     - Number of player cards.
//   dealer_count[2:0]     - Number of dealer cards.
//   player_card*[5:0]     - Player card IDs.
//   dealer_card*[5:0]     - Dealer card IDs.
//   player_score[5:0]     - Player score.
//   dealer_score[5:0]     - Dealer score.
//   result[1:0]           - Result code.
//   sprite_pixel_on[0]    - Pixel read from sprite_reader.
//
// Outputs:
//   sprite_x[3:0], sprite_y[4:0] - Local sprite coordinates for sprite_reader.
//   r[7:0], g[7:0], b[7:0]       - RGB color for video_driver.
module vga_renderer (
    input  logic       clk,
    input  logic       reset,
    input  logic [9:0] x,
    input  logic [8:0] y,
    input  logic [3:0] game_state,
    input  logic [2:0] player_count,
    input  logic [2:0] dealer_count,
    input  logic [5:0] player_card0,
    input  logic [5:0] player_card1,
    input  logic [5:0] player_card2,
    input  logic [5:0] player_card3,
    input  logic [5:0] player_card4,
    input  logic [5:0] dealer_card0,
    input  logic [5:0] dealer_card1,
    input  logic [5:0] dealer_card2,
    input  logic [5:0] dealer_card3,
    input  logic [5:0] dealer_card4,
    input  logic [5:0] player_score,
    input  logic [5:0] dealer_score,
    input  logic [1:0] result,
    input  logic       sprite_pixel_on,

    output logic [3:0] sprite_x,
    output logic [4:0] sprite_y,
    output logic [7:0] r,
    output logic [7:0] g,
    output logic [7:0] b
);

    import blackjack_pkg::*;

    localparam int CARD_W = 16;
    localparam int CARD_H = 30;

    logic inside_card;
    logic [9:0] card_left;
    logic [8:0] card_top;
    logic [3:0] card_local_x;
    logic [4:0] card_local_y;
    logic [5:0] selected_card_id;
    logic [1:0] selected_suit;
    logic       is_red_suit;

    logic card_border_pixel;
    logic card_rank_pixel;
    logic card_suit_pixel;
    logic rom_corner_pixel;
    logic dealer_label_pixel;
    logic player_label_pixel;
    logic dealer_score_pixel;
    logic player_score_pixel;
    logic result_text_pixel;
    logic idle_text_pixel;
    logic text_pixel;

    assign selected_suit = card_suit(selected_card_id);
    assign is_red_suit = (selected_suit == 2'd1) || (selected_suit == 2'd2);

    // Decode the rank number from the card ID: Ace=1, Jack=11, Queen=12, King=13.
    function logic [3:0] card_rank(input logic [5:0] card_id);
        logic [5:0] rank_wide;
        begin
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

            card_rank = rank_wide[3:0];
        end
    endfunction

    // Decode the suit from the card ID: 0=S, 1=H, 2=D, 3=C.
    function logic [1:0] card_suit(input logic [5:0] card_id);
        begin
            if (card_id < 6'd13)
                card_suit = 2'd0;
            else if (card_id < 6'd26)
                card_suit = 2'd1;
            else if (card_id < 6'd39)
                card_suit = 2'd2;
            else if (card_id < 6'd52)
                card_suit = 2'd3;
            else
                card_suit = 2'd0;
        end
    endfunction

    // Convert card rank to its display character.
    function logic [7:0] rank_char(input logic [3:0] rank);
        begin
            case (rank)
                4'd1:  rank_char = "A";
                4'd2:  rank_char = "2";
                4'd3:  rank_char = "3";
                4'd4:  rank_char = "4";
                4'd5:  rank_char = "5";
                4'd6:  rank_char = "6";
                4'd7:  rank_char = "7";
                4'd8:  rank_char = "8";
                4'd9:  rank_char = "9";
                4'd10: rank_char = "T";
                4'd11: rank_char = "J";
                4'd12: rank_char = "Q";
                4'd13: rank_char = "K";
                default: rank_char = " ";
            endcase
        end
    endfunction

    // Draw one pixel from a larger 9x9 suit symbol.
    function logic suit_pixel(input logic [1:0] suit,
                              input logic [3:0] px,
                              input logic [3:0] py);
        logic [80:0] glyph;
        logic [6:0] bit_index;
        begin
            glyph = 81'b0;

            case (suit)
                2'd0: glyph = {9'b000010000, 9'b000111000, 9'b001111100,
                                9'b011111110, 9'b111111111, 9'b001111100,
                                9'b000111000, 9'b000010000, 9'b000111000}; // spade
                2'd1: glyph = {9'b011000110, 9'b111101111, 9'b111111111,
                                9'b111111111, 9'b011111110, 9'b001111100,
                                9'b000111000, 9'b000010000, 9'b000000000}; // heart
                2'd2: glyph = {9'b000010000, 9'b000111000, 9'b001111100,
                                9'b011111110, 9'b111111111, 9'b011111110,
                                9'b001111100, 9'b000111000, 9'b000010000}; // diamond
                2'd3: glyph = {9'b000010000, 9'b000111000, 9'b000111000,
                                9'b011101110, 9'b111111111, 9'b011101110,
                                9'b000111000, 9'b000010000, 9'b000111000}; // club
                default: glyph = 81'b0;
            endcase

            bit_index = ({3'b000, py} * 7'd9) + {3'b000, px};
            if ((px < 4'd9) && (py < 4'd9))
                suit_pixel = glyph[7'd80 - bit_index];
            else
                suit_pixel = 1'b0;
        end
    endfunction

    // Convert a 0-9 value to an ASCII digit.
    function logic [7:0] digit_char(input logic [3:0] digit);
        begin
            case (digit)
                4'd0: digit_char = "0";
                4'd1: digit_char = "1";
                4'd2: digit_char = "2";
                4'd3: digit_char = "3";
                4'd4: digit_char = "4";
                4'd5: digit_char = "5";
                4'd6: digit_char = "6";
                4'd7: digit_char = "7";
                4'd8: digit_char = "8";
                4'd9: digit_char = "9";
                default: digit_char = " ";
            endcase
        end
    endfunction

    // Return one 5x7 font pixel.  px is 0..4 and py is 0..6.
    function logic font_pixel(input logic [7:0] char_code,
                              input logic [2:0] px,
                              input logic [2:0] py);
        logic [34:0] glyph;
        logic [5:0] bit_index;
        begin
            glyph = 35'b0;
            case (char_code)
                "0": glyph = {5'b01110, 5'b10001, 5'b10011, 5'b10101, 5'b11001, 5'b10001, 5'b01110};
                "1": glyph = {5'b00100, 5'b01100, 5'b00100, 5'b00100, 5'b00100, 5'b00100, 5'b01110};
                "2": glyph = {5'b01110, 5'b10001, 5'b00001, 5'b00010, 5'b00100, 5'b01000, 5'b11111};
                "3": glyph = {5'b11110, 5'b00001, 5'b00001, 5'b01110, 5'b00001, 5'b00001, 5'b11110};
                "4": glyph = {5'b10010, 5'b10010, 5'b10010, 5'b11111, 5'b00010, 5'b00010, 5'b00010};
                "5", "S": glyph = {5'b11111, 5'b10000, 5'b10000, 5'b11110, 5'b00001, 5'b00001, 5'b11110};
                "6": glyph = {5'b01110, 5'b10000, 5'b10000, 5'b11110, 5'b10001, 5'b10001, 5'b01110};
                "7": glyph = {5'b11111, 5'b00001, 5'b00010, 5'b00100, 5'b01000, 5'b01000, 5'b01000};
                "8": glyph = {5'b01110, 5'b10001, 5'b10001, 5'b01110, 5'b10001, 5'b10001, 5'b01110};
                "9": glyph = {5'b01110, 5'b10001, 5'b10001, 5'b01111, 5'b00001, 5'b00001, 5'b01110};
                "A": glyph = {5'b01110, 5'b10001, 5'b10001, 5'b11111, 5'b10001, 5'b10001, 5'b10001};
                "D": glyph = {5'b11110, 5'b10001, 5'b10001, 5'b10001, 5'b10001, 5'b10001, 5'b11110};
                "E": glyph = {5'b11111, 5'b10000, 5'b10000, 5'b11110, 5'b10000, 5'b10000, 5'b11111};
                "I": glyph = {5'b11111, 5'b00100, 5'b00100, 5'b00100, 5'b00100, 5'b00100, 5'b11111};
                "J": glyph = {5'b00111, 5'b00010, 5'b00010, 5'b00010, 5'b10010, 5'b10010, 5'b01100};
                "K": glyph = {5'b10001, 5'b10010, 5'b10100, 5'b11000, 5'b10100, 5'b10010, 5'b10001};
                "L": glyph = {5'b10000, 5'b10000, 5'b10000, 5'b10000, 5'b10000, 5'b10000, 5'b11111};
                "N": glyph = {5'b10001, 5'b11001, 5'b10101, 5'b10011, 5'b10001, 5'b10001, 5'b10001};
                "P": glyph = {5'b11110, 5'b10001, 5'b10001, 5'b11110, 5'b10000, 5'b10000, 5'b10000};
                "Q": glyph = {5'b01110, 5'b10001, 5'b10001, 5'b10001, 5'b10101, 5'b10010, 5'b01101};
                "R": glyph = {5'b11110, 5'b10001, 5'b10001, 5'b11110, 5'b10100, 5'b10010, 5'b10001};
                "T": glyph = {5'b11111, 5'b00100, 5'b00100, 5'b00100, 5'b00100, 5'b00100, 5'b00100};
                "W": glyph = {5'b10001, 5'b10001, 5'b10001, 5'b10101, 5'b10101, 5'b10101, 5'b01010};
                "Y": glyph = {5'b10001, 5'b10001, 5'b01010, 5'b00100, 5'b00100, 5'b00100, 5'b00100};
                ":": glyph = {5'b00000, 5'b00100, 5'b00100, 5'b00000, 5'b00100, 5'b00100, 5'b00000};
                default: glyph = 35'b0;
            endcase

            bit_index = ({3'b000, py} * 6'd5) + {3'b000, px};
            if ((px < 3'd5) && (py < 3'd7))
                font_pixel = glyph[6'd34 - bit_index];
            else
                font_pixel = 1'b0;
        end
    endfunction

    // Draw one 5x7 character at normal or 2x scale.
    function logic draw_char(input logic [7:0] char_code,
                             input logic [9:0] pixel_x,
                             input logic [8:0] pixel_y,
                             input logic [9:0] left,
                             input logic [8:0] top,
                             input logic       scale2);
        logic [9:0] dx;
        logic [8:0] dy;
        logic [2:0] font_x;
        logic [2:0] font_y;
        begin
            draw_char = 1'b0;
            dx = 10'd0;
            dy = 9'd0;
            font_x = 3'd0;
            font_y = 3'd0;

            if (pixel_x >= left && pixel_y >= top) begin
                dx = pixel_x - left;
                dy = pixel_y - top;

                if (scale2) begin
                    if ((dx < 10'd10) && (dy < 9'd14)) begin
                        font_x = dx[3:1];
                        font_y = dy[3:1];
                        draw_char = font_pixel(char_code, font_x, font_y);
                    end
                end
                else begin
                    if ((dx < 10'd5) && (dy < 9'd7)) begin
                        font_x = dx[2:0];
                        font_y = dy[2:0];
                        draw_char = font_pixel(char_code, font_x, font_y);
                    end
                end
            end
        end
    endfunction

    // Character lookup for fixed labels/messages.
    function logic [7:0] word_char(input logic [2:0] word_id,
                                   input logic [3:0] index);
        begin
            word_char = " ";
            case (word_id)
                3'd0: begin  // DEALER
                    case (index)
                        4'd0: word_char = "D";
                        4'd1: word_char = "E";
                        4'd2: word_char = "A";
                        4'd3: word_char = "L";
                        4'd4: word_char = "E";
                        4'd5: word_char = "R";
                    endcase
                end
                3'd1: begin  // PLAYER
                    case (index)
                        4'd0: word_char = "P";
                        4'd1: word_char = "L";
                        4'd2: word_char = "A";
                        4'd3: word_char = "Y";
                        4'd4: word_char = "E";
                        4'd5: word_char = "R";
                    endcase
                end
                3'd2: begin  // PLAYER WINS
                    case (index)
                        4'd0:  word_char = "P";
                        4'd1:  word_char = "L";
                        4'd2:  word_char = "A";
                        4'd3:  word_char = "Y";
                        4'd4:  word_char = "E";
                        4'd5:  word_char = "R";
                        4'd7:  word_char = "W";
                        4'd8:  word_char = "I";
                        4'd9:  word_char = "N";
                        4'd10: word_char = "S";
                        default: word_char = " ";
                    endcase
                end
                3'd3: begin  // DEALER WINS
                    case (index)
                        4'd0:  word_char = "D";
                        4'd1:  word_char = "E";
                        4'd2:  word_char = "A";
                        4'd3:  word_char = "L";
                        4'd4:  word_char = "E";
                        4'd5:  word_char = "R";
                        4'd7:  word_char = "W";
                        4'd8:  word_char = "I";
                        4'd9:  word_char = "N";
                        4'd10: word_char = "S";
                        default: word_char = " ";
                    endcase
                end
                3'd4: begin  // TIE
                    case (index)
                        4'd0: word_char = "T";
                        4'd1: word_char = "I";
                        4'd2: word_char = "E";
                    endcase
                end
                3'd5: begin  // START
                    case (index)
                        4'd0: word_char = "S";
                        4'd1: word_char = "T";
                        4'd2: word_char = "A";
                        4'd3: word_char = "R";
                        4'd4: word_char = "T";
                    endcase
                end
            endcase
        end
    endfunction

    // Draw a fixed word with 6-pixel character spacing.
    function logic draw_word(input logic [2:0] word_id,
                             input logic [3:0] length,
                             input logic [9:0] pixel_x,
                             input logic [8:0] pixel_y,
                             input logic [9:0] left,
                             input logic [8:0] top);
        logic [3:0] i;
        logic pixel;
        begin
            pixel = 1'b0;
            for (i = 4'd0; i < 4'd12; i = i + 4'd1) begin
                if (i < length)
                    pixel = pixel | draw_char(word_char(word_id, i),
                                              pixel_x,
                                              pixel_y,
                                              left + ({6'd0, i} * 10'd6),
                                              top,
                                              1'b0);
            end
            draw_word = pixel;
        end
    endfunction

    // Draw score text as L:NN, where L is D or P.
    function logic draw_score(input logic [7:0] label_char,
                              input logic [5:0] score,
                              input logic [9:0] pixel_x,
                              input logic [8:0] pixel_y,
                              input logic [9:0] left,
                              input logic [8:0] top);
        logic [3:0] tens_digit;
        logic [3:0] ones_digit;
        logic [5:0] ones_wide;
        begin
            if (score >= 6'd30) begin
                tens_digit = 4'd3;
                ones_wide = score - 6'd30;
            end
            else if (score >= 6'd20) begin
                tens_digit = 4'd2;
                ones_wide = score - 6'd20;
            end
            else if (score >= 6'd10) begin
                tens_digit = 4'd1;
                ones_wide = score - 6'd10;
            end
            else begin
                tens_digit = 4'd0;
                ones_wide = score;
            end

            ones_digit = ones_wide[3:0];

            draw_score = draw_char(label_char, pixel_x, pixel_y, left, top, 1'b0) |
                         draw_char(":", pixel_x, pixel_y, left + 10'd6, top, 1'b0) |
                         draw_char(digit_char(tens_digit), pixel_x, pixel_y, left + 10'd12, top, 1'b0) |
                         draw_char(digit_char(ones_digit), pixel_x, pixel_y, left + 10'd18, top, 1'b0);
        end
    endfunction

    // Select which card rectangle the current pixel is inside.
    always_comb begin
        inside_card      = 1'b0;
        card_left        = 10'd0;
        card_top         = 9'd0;
        selected_card_id = 6'd63;

        // Dealer row.
        if ((y >= 9'd18) && (y < 9'd48)) begin
            if ((x >= 10'd20) && (x < 10'd36) && (dealer_count > 3'd0)) begin
                inside_card = 1'b1;
                card_left = 10'd20;
                card_top = 9'd18;
                selected_card_id = dealer_card0;
            end
            else if ((x >= 10'd40) && (x < 10'd56) && (dealer_count > 3'd1)) begin
                inside_card = 1'b1;
                card_left = 10'd40;
                card_top = 9'd18;
                selected_card_id = dealer_card1;
            end
            else if ((x >= 10'd60) && (x < 10'd76) && (dealer_count > 3'd2)) begin
                inside_card = 1'b1;
                card_left = 10'd60;
                card_top = 9'd18;
                selected_card_id = dealer_card2;
            end
            else if ((x >= 10'd80) && (x < 10'd96) && (dealer_count > 3'd3)) begin
                inside_card = 1'b1;
                card_left = 10'd80;
                card_top = 9'd18;
                selected_card_id = dealer_card3;
            end
            else if ((x >= 10'd100) && (x < 10'd116) && (dealer_count > 3'd4)) begin
                inside_card = 1'b1;
                card_left = 10'd100;
                card_top = 9'd18;
                selected_card_id = dealer_card4;
            end
        end

        // Player row.
        if ((y >= 9'd70) && (y < 9'd100)) begin
            if ((x >= 10'd20) && (x < 10'd36) && (player_count > 3'd0)) begin
                inside_card = 1'b1;
                card_left = 10'd20;
                card_top = 9'd70;
                selected_card_id = player_card0;
            end
            else if ((x >= 10'd40) && (x < 10'd56) && (player_count > 3'd1)) begin
                inside_card = 1'b1;
                card_left = 10'd40;
                card_top = 9'd70;
                selected_card_id = player_card1;
            end
            else if ((x >= 10'd60) && (x < 10'd76) && (player_count > 3'd2)) begin
                inside_card = 1'b1;
                card_left = 10'd60;
                card_top = 9'd70;
                selected_card_id = player_card2;
            end
            else if ((x >= 10'd80) && (x < 10'd96) && (player_count > 3'd3)) begin
                inside_card = 1'b1;
                card_left = 10'd80;
                card_top = 9'd70;
                selected_card_id = player_card3;
            end
            else if ((x >= 10'd100) && (x < 10'd116) && (player_count > 3'd4)) begin
                inside_card = 1'b1;
                card_left = 10'd100;
                card_top = 9'd70;
                selected_card_id = player_card4;
            end
        end
    end  // always_comb

    // Feed local sprite coordinates to the sprite ROM even though the MVP
    // display does not use the returned pattern visually.
    always_comb begin
        if (inside_card) begin
            card_local_x = x[3:0] - card_left[3:0];
            card_local_y = y[4:0] - card_top[4:0];
            sprite_x = card_local_x;

            if (card_local_y < 5'd24)
                sprite_y = card_local_y;
            else
                sprite_y = 5'd0;
        end
        else begin
            card_local_x = 4'd0;
            card_local_y = 5'd0;
            sprite_x = 4'd0;
            sprite_y = 5'd0;
        end
    end  // always_comb

    // Draw the large card rank, a simple suit mark, and a one-pixel white border.
    always_comb begin
        card_border_pixel = 1'b0;
        card_rank_pixel = 1'b0;
        card_suit_pixel = 1'b0;
        rom_corner_pixel = 1'b0;

        if (inside_card) begin
            card_border_pixel = (card_local_x == 4'd0) || (card_local_x == 4'd15) ||
                                (card_local_y == 5'd0) || (card_local_y == 5'd29);
            rom_corner_pixel = sprite_pixel_on && (card_local_x == 4'd14) && (card_local_y == 5'd22);

            card_rank_pixel = draw_char(rank_char(card_rank(selected_card_id)),
                                        x,
                                        y,
                                        card_left + 10'd3,
                                        card_top + 9'd2,
                                        1'b1);

            if ((card_local_x >= 4'd4) && (card_local_x < 4'd13) &&
                (card_local_y >= 5'd19) && (card_local_y < 5'd28)) begin
                card_suit_pixel = suit_pixel(selected_suit,
                                             card_local_x - 4'd4,
                                             card_local_y - 5'd19);
            end
        end
    end  // always_comb

    // Draw readable fixed labels, scores, and result text.
    always_comb begin
        dealer_label_pixel = draw_word(3'd0, 4'd6, x, y, 10'd20, 9'd7);
        player_label_pixel = draw_word(3'd1, 4'd6, x, y, 10'd20, 9'd59);
        dealer_score_pixel = draw_score("D", dealer_score, x, y, 10'd126, 9'd20);
        player_score_pixel = draw_score("P", player_score, x, y, 10'd126, 9'd72);
        idle_text_pixel = (game_state == S_IDLE) && draw_word(3'd5, 4'd5, x, y, 10'd65, 9'd52);

        result_text_pixel = 1'b0;
        if (result == R_PLAYER_WIN)
            result_text_pixel = draw_word(3'd2, 4'd11, x, y, 10'd47, 9'd51);
        else if (result == R_DEALER_WIN)
            result_text_pixel = draw_word(3'd3, 4'd11, x, y, 10'd47, 9'd51);
        else if (result == R_TIE)
            result_text_pixel = draw_word(3'd4, 4'd3, x, y, 10'd71, 9'd51);

        text_pixel = dealer_label_pixel | player_label_pixel |
                     dealer_score_pixel | player_score_pixel |
                     result_text_pixel | idle_text_pixel;
    end  // always_comb

    // RGB color selection.
    always_comb begin
        // White background.
        r = 8'd255;
        g = 8'd255;
        b = 8'd255;

        // Plain black cards.
        if (inside_card) begin
            r = 8'd0;
            g = 8'd0;
            b = 8'd0;

            if (card_border_pixel || rom_corner_pixel) begin
                r = 8'd255;
                g = 8'd255;
                b = 8'd255;
            end

            if (card_rank_pixel || card_suit_pixel) begin
                if (is_red_suit) begin
                    r = 8'd255;
                    g = 8'd0;
                    b = 8'd0;
                end
                else begin
                    r = 8'd255;
                    g = 8'd255;
                    b = 8'd255;
                end
            end
        end

        // All screen labels, scores, and result messages use black text.
        if (text_pixel) begin
            r = 8'd0;
            g = 8'd0;
            b = 8'd0;
        end
    end  // always_comb

endmodule  // vga_renderer
