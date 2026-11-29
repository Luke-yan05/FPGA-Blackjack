// input_handler synchronizes active-low button inputs and creates one-cycle pulses.
//
// Inputs:
//   clk[0]          - 50 MHz clock.
//   reset_switch[0] - Reset switch, active high.
//   key[3:0]        - Active-low keys from DE1-SoC.
//                     KEY0 = reset, KEY1 = hit, KEY2 = stand, KEY3 = start.
//
// Outputs:
//   reset[0]        - Active-high reset from SW9 or KEY0.
//   start_pulse[0]  - One-cycle pulse from KEY3 press.
//   hit_pulse[0]    - One-cycle pulse from KEY1 press.
//   stand_pulse[0]  - One-cycle pulse from KEY2 press.
module input_handler (
    input  logic       clk,
    input  logic       reset_switch,
    input  logic [3:0] key,
    output logic       reset,
    output logic       start_pulse,
    output logic       hit_pulse,
    output logic       stand_pulse
);

    logic key0_now, key1_now, key2_now, key3_now;
    logic key1_prev, key2_prev, key3_prev;

    // Convert active-low keys to active-high button signals.
    assign key0_now = ~key[0];
    assign key1_now = ~key[1];
    assign key2_now = ~key[2];
    assign key3_now = ~key[3];

    assign reset = reset_switch | key0_now;

    // Generate one-cycle pulses when a button changes from unpressed to pressed.
    always_ff @(posedge clk) begin
        if (reset) begin
            key1_prev   <= 1'b0;
            key2_prev   <= 1'b0;
            key3_prev   <= 1'b0;
            hit_pulse   <= 1'b0;
            stand_pulse <= 1'b0;
            start_pulse <= 1'b0;
        end
        else begin
            hit_pulse   <= key1_now & ~key1_prev;
            stand_pulse <= key2_now & ~key2_prev;
            start_pulse <= key3_now & ~key3_prev;

            key1_prev <= key1_now;
            key2_prev <= key2_now;
            key3_prev <= key3_now;
        end
    end  // always_ff

endmodule  // input_handler
