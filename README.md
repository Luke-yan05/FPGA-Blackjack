# FPGA Blackjack

A SystemVerilog blackjack game for the Terasic DE1-SoC. VGA output displays the cards and game state. The board's push buttons control play.

| Control | Action |
| --- | --- |
| KEY0 or SW9 | Reset |
| KEY1 | Hit |
| KEY2 | Stand |
| KEY3 | Start |

## Build and program

Open `DE1_SoC.qpf` in Quartus Prime with Cyclone V device support. The project was last saved in Quartus Prime Lite 17.0. Compile the project, then use Quartus Programmer to load `output_files/DE1_SoC.sof` onto the DE1-SoC. The included `ProgramTheDE1_SoC.cdf` defines the JTAG chain.

## Simulate

Open ModelSim-Altera with the Quartus simulation libraries and set its working directory to the repository root. Run `do runlab.do DE1_SoC` for the top-level testbench, or substitute a module with its own testbench, such as `blackjack_game` or `input_handler`.
