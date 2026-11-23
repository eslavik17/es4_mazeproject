module gamestate(
  input logic clk,
  input logic [7:0] key_pressed,
  input logic done,
  input logic reset,
  output logic [3:0] curr_state);
