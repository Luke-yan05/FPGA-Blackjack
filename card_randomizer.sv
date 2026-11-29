// card_randomizer creates a pseudo-random card ID from 0 to 51.
//
// Inputs:
//   clk[0]   - Clock.
//   reset[0] - Active-high reset.
//
// Outputs:
//   card_id[5:0] - Candidate card ID. This version allows duplicates.
module card_randomizer (
    input  logic       clk,
    input  logic       reset,
    output logic [5:0] card_id
);

    logic [15:0] lfsr;
    logic feedback;

    assign feedback = lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10];

    // Advance the LFSR every clock.
    always_ff @(posedge clk) begin
        if (reset)
            lfsr <= 16'hACE1;
        else
            lfsr <= {lfsr[14:0], feedback};
    end  // always_ff

    // Map 6 random bits into 0 through 51.
    always_comb begin
        if (lfsr[5:0] < 6'd52)
            card_id = lfsr[5:0];
        else
            card_id = lfsr[5:0] - 6'd52;
    end  // always_comb

endmodule  // card_randomizer
