// sprite_reader converts local sprite x/y coordinates into a ROM address.
//
// Inputs:
//   clk[0]        - ROM clock.
//   sprite_x[3:0] - X coordinate inside a 16-pixel-wide sprite.
//   sprite_y[4:0] - Y coordinate inside a 24-pixel-tall sprite.
//
// Outputs:
//   pixel_on[0]   - 1 when the sprite pixel should be drawn.
//
// Connections:
//   This module instantiates the Quartus-generated sprite_ROM 1-port ROM IP.
//   The ROM must use WIDTH=1 and DEPTH=384 with sprite_ROM.mif.
module sprite_reader (
    input  logic       clk,
    input  logic [3:0] sprite_x,
    input  logic [4:0] sprite_y,
    output logic       pixel_on
);

    logic [8:0] rom_addr;
    logic [0:0] rom_data;

    // Convert 16-by-24 coordinate into a linear address.
    assign rom_addr = {sprite_y, 4'b0000} + sprite_x;

    // Quartus-generated ROM IP. Rename this instance/module if your IP name differs.
    sprite_ROM rom (
        .address(rom_addr),
        .clock(clk),
        .q(rom_data)
    );

    assign pixel_on = rom_data[0];

endmodule  // sprite_reader
