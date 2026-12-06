// player_position.sv
// Keeps track of where the player is in the maze.
// Each arrow key press tries to move the player one cell.
// The move only happens if the new cell is inside the maze and is not a wall.
//
// Connections to other files (done in top.sv):
//   next_x  -> maze_design tile_column   (which column we want to check)
//   next_y  -> maze_design tile_row      (which row we want to check)
//   wall    <- maze_design wall          (1 if that cell is a wall)
//   is_end  <- maze_design is_end        (1 if that cell is the finish)
//   enable  <- gamestate (high when curr_state is playing)
//   up, down, left, right <- the keyboard decoder (still to be written)
//   player_x, player_y, direction -> display (to draw the block and its eyes)
//   win -> timer stop, and gamestate (done and won inputs)

module player_position #(
	// These parameters are settings we can change from top.sv without editing this file.
	// WIDTH and HEIGHT must match the maze size in maze_design.sv (40 by 30 tiles).
	parameter [6:0] WIDTH = 7'd40,
	parameter [6:0] HEIGHT = 7'd30,
	// The cell where the player starts. This matches start_col and start_row in maze_design.sv.
	parameter [6:0] START_X = 7'd2,
	parameter [6:0] START_Y = 7'd2
) (
	input logic clk,      // the game clock
	input logic reset,    // puts the player back at the start
	input logic enable,   // 1 only while the game is in the playing state
	input logic up, down, left, right,  // key presses for each direction
	input logic wall,     // from maze_design: is the cell we want a wall?
	input logic is_end,   // from maze_design: is the cell we want the finish?
	output logic [6:0] next_x, next_y,      // the cell we want to move into (goes to maze_design)
	output logic [6:0] player_x, player_y,  // the cell the player is in now (goes to display)
	output logic [1:0] direction,           // which way the player faces: 0 up, 1 down, 2 left, 3 right
	output logic win                        // 1 once the player reaches the end cell
);

	// These remember what each key was on the last clock cycle.
	// We use them to tell the difference between a new press and a key that is still held down.
	logic up_prev, down_prev, left_prev, right_prev;

	// These are 1 for exactly one clock cycle when a key goes from not pressed to pressed.
	logic up_rise, down_rise, left_rise, right_rise;

	logic req_valid;      // 1 if any key was just pressed
	logic [1:0] req_dir;  // which direction was just asked for
	logic in_bounds;      // 1 if the move would stay inside the maze edges
	logic can_move;       // 1 if the move is allowed (inside the maze and not a wall)

	// A key press is when the key is 1 now and was 0 before.
	assign up_rise = up & ~up_prev;
	assign down_rise = down & ~down_prev;
	assign left_rise = left & ~left_prev;
	assign right_rise = right & ~right_prev;

	// A request is valid if any of the four keys was just pressed.
	assign req_valid = up_rise | down_rise | left_rise | right_rise;

	// Pick the direction. If two keys are pressed at the same time,
	// the order of priority is up, then down, then left, then right.
	assign req_dir = up_rise ? 2'd0 : down_rise ? 2'd1 : left_rise ? 2'd2 : 2'd3;

	// Check that the move would not go off the edge of the maze.
	// Up and left stop at 0. Down and right stop at the last row or column.
	assign in_bounds = (req_dir == 2'd0) ? (player_y != 7'd0) :
	                   (req_dir == 2'd1) ? (player_y + 7'd1 < HEIGHT) :
	                   (req_dir == 2'd2) ? (player_x != 7'd0) :
	                                       (player_x + 7'd1 < WIDTH);

	// The move is allowed only if it stays in the maze AND the cell is not a wall.
	// This is where the wall check happens. The wall signal comes from maze_design.
	assign can_move = in_bounds && !wall;

	// Work out the cell we want to move into.
	// If no key was pressed, we just ask about the cell we are already in.
	// These two signals go to maze_design, which answers with wall and is_end.
	assign next_x = !req_valid ? player_x :
	                (req_dir == 2'd2) ? player_x - 7'd1 :
	                (req_dir == 2'd3) ? player_x + 7'd1 : player_x;
	assign next_y = !req_valid ? player_y :
	                (req_dir == 2'd0) ? player_y - 7'd1 :
	                (req_dir == 2'd1) ? player_y + 7'd1 : player_y;

	// This block runs on every rising edge of the clock.
	always_ff @(posedge clk) begin
		// Remember the keys for the next cycle so we can spot new presses.
		up_prev <= up;
		down_prev <= down;
		left_prev <= left;
		right_prev <= right;

		if (reset || !enable) begin
			// Not playing: put the player back at the start, face right, and clear win.
			// This means every new game starts fresh when enable goes high again.
			player_x <= START_X;
			player_y <= START_Y;
			direction <= 2'd3;
			win <= 1'b0;
		end else if (req_valid && !win) begin
			// A key was pressed and the game is not already won.
			// Turn the player to face the new direction, even if the move is blocked.
			direction <= req_dir;
			if (can_move) begin
				// The cell is free, so move into it.
				player_x <= next_x;
				player_y <= next_y;
				// If that cell is the finish, the player has won.
				if (is_end) win <= 1'b1;
			end
		end
	end

endmodule
