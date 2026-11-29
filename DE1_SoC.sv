// DE1_SoC is the top-level module for the FPGA Blackjack project.
// It connects physical inputs CLOCK_50, SW[9:0], and KEY[3:0] to the
// input handler, Blackjack game logic, VGA renderer, sprite ROM wrapper,
// and provided video_driver.
//
// Inputs:
//   CLOCK_50[0]  - 50 MHz board clock.
//   SW[9:0]      - Switch inputs. SW[9] is also treated as reset.
//   KEY[3:0]     - Active-low push buttons:
//                  KEY0 = reset, KEY1 = hit, KEY2 = stand, KEY3 = start.
//
// Outputs:
//   HEX0-HEX5[6:0] - Unused 7-segment displays, driven off.
//   LEDR[9:0]      - Debug LEDs.
//   VGA_*          - VGA display outputs connected to video_driver.
module DE1_SoC (
    input  logic        CLOCK_50,
    input  logic [9:0]  SW,
    input  logic [3:0]  KEY,

    output logic [6:0]  HEX0,
    output logic [6:0]  HEX1,
    output logic [6:0]  HEX2,
    output logic [6:0]  HEX3,
    output logic [6:0]  HEX4,
    output logic [6:0]  HEX5,
    output logic [9:0]  LEDR,

    output logic [7:0]  VGA_R,
    output logic [7:0]  VGA_G,
    output logic [7:0]  VGA_B,
    output logic        VGA_CLK,
    output logic        VGA_HS,
    output logic        VGA_VS,
    output logic        VGA_BLANK_N,
    output logic        VGA_SYNC_N
);

    localparam int SCREEN_WIDTH  = 160;
    localparam int SCREEN_HEIGHT = 120;

    logic reset;
    logic start_pulse;
    logic hit_pulse;
    logic stand_pulse;

    logic [3:0] game_state;
    logic [2:0] player_count;
    logic [2:0] dealer_count;
    logic [5:0] player_card0, player_card1, player_card2, player_card3, player_card4;
    logic [5:0] dealer_card0, dealer_card1, dealer_card2, dealer_card3, dealer_card4;
    logic [5:0] player_score;
    logic [5:0] dealer_score;
    logic [1:0] result;

    logic [9:0] pixel_x;
    logic [8:0] pixel_y;
    logic [7:0] red;
    logic [7:0] green;
    logic [7:0] blue;

    logic [3:0] sprite_x;
    logic [4:0] sprite_y;
    logic       sprite_pixel_on;

    // Create clean one-cycle pulses from the active-low push buttons.
    input_handler inputs (
        .clk(CLOCK_50),
        .reset_switch(SW[9]),
        .key(KEY),
        .reset(reset),
        .start_pulse(start_pulse),
        .hit_pulse(hit_pulse),
        .stand_pulse(stand_pulse)
    );

    // Run the Blackjack controller and datapath.
    blackjack_game game (
        .clk(CLOCK_50),
        .reset(reset),
        .start_pulse(start_pulse),
        .hit_pulse(hit_pulse),
        .stand_pulse(stand_pulse),
        .game_state(game_state),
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
        .result(result)
    );

    // Read one pixel from the generated Quartus sprite_ROM IP.
    sprite_reader sprite_pixels (
        .clk(CLOCK_50),
        .sprite_x(sprite_x),
        .sprite_y(sprite_y),
        .pixel_on(sprite_pixel_on)
    );

    // Draw table, cards, scores, and status using current VGA scan coordinate.
    vga_renderer renderer (
        .clk(CLOCK_50),
        .reset(reset),
        .x(pixel_x),
        .y(pixel_y),
        .game_state(game_state),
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
        .sprite_pixel_on(sprite_pixel_on),
        .sprite_x(sprite_x),
        .sprite_y(sprite_y),
        .r(red),
        .g(green),
        .b(blue)
    );

    // Provided VGA driver from the new tutorial.
    video_driver #(
        .WIDTH(SCREEN_WIDTH),
        .HEIGHT(SCREEN_HEIGHT)
    ) vga (
        .CLOCK_50(CLOCK_50),
        .reset(reset),
        .r(red),
        .g(green),
        .b(blue),
        .x(pixel_x),
        .y(pixel_y),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_CLK(VGA_CLK),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS),
        .VGA_BLANK_N(VGA_BLANK_N),
        .VGA_SYNC_N(VGA_SYNC_N)
    );

    // Drive unused displays off.
    assign HEX0 = 7'b1111111;
    assign HEX1 = 7'b1111111;
    assign HEX2 = 7'b1111111;
    assign HEX3 = 7'b1111111;
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;

    // Debug LEDs.
    assign LEDR[0]   = start_pulse;
    assign LEDR[1]   = hit_pulse;
    assign LEDR[2]   = stand_pulse;
    assign LEDR[6:3] = game_state;
    assign LEDR[9:7] = player_count;

endmodule  // DE1_SoC
