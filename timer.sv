// timer.sv
// A countdown timer for the maze game. It counts down from 90 seconds.
// It also tells us how many seconds the player used.
//
// Connections to other files (done in top.sv):
//   start        <- high while gamestate is in the playing state
//   stop         <- win from player_position (freezes the timer when the player wins)
//   time_up      -> gamestate (combined with win to make the done input)
//   seconds_left -> display or the seven segment display (shows the countdown)
//   time_taken   -> leaderboard (the score that gets saved)

module timer #(
	// CLK_FREQ is how many clock cycles make one second.
	// The UPduino clock is set to 12 MHz, which is 12,000,000 cycles per second.
	parameter CLK_FREQ = 12_000_000,
	// How many seconds the player gets. This can be changed from top.sv.
	parameter [6:0] START_SECONDS = 7'd90
) (
	input logic clk,     // the game clock (12 MHz)
	input logic reset,   // puts the timer back to the beginning
	input logic start,   // a new rising edge starts the countdown
	input logic stop,    // freezes the timer (the player won)
	output logic [6:0] seconds_left,  // seconds remaining (goes to display)
	output logic [6:0] time_taken,    // seconds used so far (goes to leaderboard)
	output logic time_up              // 1 when the countdown reaches 0 (goes to gamestate)
);

	// Counts clock cycles. When it reaches CLK_FREQ, one second has passed.
	// It has 24 bits because 12,000,000 is bigger than what 16 bits can hold.
	logic [23:0] tick_count;

	// 1 while the timer is counting down.
	logic running;

	// Remembers what start was last cycle, so we only react to a new rising edge.
	logic start_prev;

	// This block runs on every rising edge of the clock.
	always_ff @(posedge clk) begin
		if (reset) begin
			// Put everything back to the beginning.
			tick_count <= 24'd0;
			running <= 1'b0;
			start_prev <= 1'b0;
			seconds_left <= START_SECONDS;
			time_up <= 1'b0;
		end else begin
			// Save start for next cycle.
			start_prev <= start;

			// When start is low, clear time_up.
			// This stops an old time_up from ending the next game right away.
			if (!start) time_up <= 1'b0;

			if (start && !start_prev) begin
				// A new game began. Reset the count, reload the seconds, and start running.
				tick_count <= 24'd0;
				running <= 1'b1;
				seconds_left <= START_SECONDS;
				time_up <= 1'b0;
			end else if (stop) begin
				// The player won. Stop counting, but keep seconds_left as it is
				// so time_taken stays correct for the leaderboard.
				running <= 1'b0;
			end else if (running) begin
				if (tick_count == CLK_FREQ - 1) begin
					// One full second has passed. Start counting the next second.
					tick_count <= 24'd0;
					seconds_left <= seconds_left - 7'd1;
					// If this was the last second, stop and raise time_up.
					if (seconds_left == 7'd1) begin
						running <= 1'b0;
						time_up <= 1'b1;
					end
				end else begin
					// Not a full second yet, keep counting clock cycles.
					tick_count <= tick_count + 24'd1;
				end
			end
		end
	end

	// The seconds the player used is the start time minus the time left.
	// This is not clocked, so it updates right away when seconds_left changes.
	assign time_taken = START_SECONDS - seconds_left;

endmodule
