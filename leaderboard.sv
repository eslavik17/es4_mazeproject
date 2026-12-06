// leaderboard.sv
// Stores the 10 fastest scores (a name and a time) and keeps them in order,
// fastest first. The data is held in registers inside the FPGA,
// so it is lost when the board loses power.
//
// Connections to other files (done in top.sv):
//   save       <- one pulse from top.sv when gamestate enters the win state
//   name       <- name from get_name (8 characters, each character is 8 bits)
//   time_taken <- time_taken from timer
//   read_index <- display (which row of the leaderboard it wants to draw)
//   read_name, read_time -> display (the name and time for that row)

module leaderboard #(
	// How many scores we keep. This can be changed from top.sv.
	parameter ENTRIES = 10,
	// How many characters are in a name. This must match MAX_LEN in get_name.sv.
	parameter NAME_LEN = 8
) (
	input logic clk,     // the game clock
	input logic reset,   // clears the whole leaderboard
	input logic save,    // pulse high to add the score on name and time_taken
	input logic [0:NAME_LEN-1][7:0] name,  // the player's name (same shape as in get_name.sv)
	input logic [6:0] time_taken,          // the player's time in seconds
	input logic [3:0] read_index,          // which row to read (0 is the fastest)
	output logic [0:NAME_LEN-1][7:0] read_name,  // the name in that row (goes to display)
	output logic [6:0] read_time,                // the time in that row (goes to display)
	output logic busy,   // 1 while a new score is being inserted
	output logic done    // pulses for one cycle when the insert is finished
);

	// A time of 127 means the row is empty.
	// No real game can take that long because the timer stops at 90.
	localparam [6:0] EMPTY_TIME = 7'h7F;

	// An empty name is all spaces (hex 20 is the ASCII code for a space).
	// This matches how get_name.sv fills in the unused characters.
	localparam [NAME_LEN*8-1:0] EMPTY_NAME = {NAME_LEN{8'h20}};

	// The saved scores. names[0] and times[0] are the fastest player.
	logic [0:NAME_LEN-1][7:0] names [0:ENTRIES-1];
	logic [6:0] times [0:ENTRIES-1];

	logic save_prev;                       // save from the last cycle (to find a new pulse)
	logic [0:NAME_LEN-1][7:0] pending_name;  // the new name, held while we insert it
	logic [6:0] pending_time;              // the new time, held while we insert it
	logic inserting;                       // 1 during the cycle where the insert happens
	logic found;                           // 1 once we find where the new score belongs
	integer i;                             // loop counter
	integer slot;                          // the row where the new score will go

	// This block runs on every rising edge of the clock.
	always_ff @(posedge clk) begin
		if (reset) begin
			// Fill every row with an empty name and an empty time.
			for (i = 0; i < ENTRIES; i = i + 1) begin
				names[i] <= EMPTY_NAME;
				times[i] <= EMPTY_TIME;
			end
			save_prev <= 1'b0;
			pending_name <= EMPTY_NAME;
			pending_time <= EMPTY_TIME;
			inserting <= 1'b0;
			done <= 1'b0;
		end else begin
			save_prev <= save;
			// done is only high for one cycle, so clear it every cycle by default.
			done <= 1'b0;

			if (save && !save_prev && !inserting) begin
				// A new save pulse arrived. Copy the name and time so they
				// stay the same even if the inputs change, then insert next cycle.
				pending_name <= name;
				pending_time <= time_taken;
				inserting <= 1'b1;
			end else if (inserting) begin
				// Step 1: find the first row that has a slower time than the new one.
				// Using "<" (not "<=") means a tie goes below the earlier score.
				found = 1'b0;
				slot = 0;
				for (i = 0; i < ENTRIES; i = i + 1) begin
					if (!found && pending_time < times[i]) begin
						found = 1'b1;
						slot = i;
					end
				end

				// Step 2: if we found a spot, move the slower scores down one row.
				// The last row falls off the list. Then put the new score in the spot.
				// If no spot was found, the new score is too slow and is ignored.
				if (found) begin
					for (i = ENTRIES - 1; i > 0; i = i - 1) begin
						if (i > slot) begin
							names[i] <= names[i-1];
							times[i] <= times[i-1];
						end
					end
					names[slot] <= pending_name;
					times[slot] <= pending_time;
				end

				// The insert is finished. Tell the rest of the design.
				inserting <= 1'b0;
				done <= 1'b1;
			end
		end
	end

	// busy is high while we are inserting a score.
	assign busy = inserting;

	// Reading a row. If read_index is a real row, give back its name and time.
	// If it is out of range (10 or more), give back an empty row.
	assign read_name = (read_index < ENTRIES) ? names[read_index] : EMPTY_NAME;
	assign read_time = (read_index < ENTRIES) ? times[read_index] : EMPTY_TIME;

endmodule
