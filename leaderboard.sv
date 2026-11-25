module leaderboard (
	input logic clk,
	input logic reset,
	input logic save,
	input logic [23:0] name,
	input logic [6:0] time_taken,
	input logic [3:0] read_index,
	output logic [23:0] read_name,
	output logic [6:0] read_time,
	output logic busy,
	output logic done
);

endmodule
