module player_position (
	input logic clk,
	input logic reset,
	input logic enable,
	input logic up, down, left, right,
	input logic wall,
	output logic [5:0] next_x, next_y,
	output logic [5:0] player_x, player_y,
	output logic [1:0] direction,
	output logic win
);

endmodule
