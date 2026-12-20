module player_position #(
	parameter [6:0] WIDTH = 7'd40,
	parameter [6:0] HEIGHT = 7'd30,
	parameter [6:0] START_X = 7'd2,
	parameter [6:0] START_Y = 7'd2
) (
	input logic clk,
	input logic reset,
	input logic enable,
        input logic [7:0] key_pressed,
	input logic [2:0] state,
	output logic [6:0] player_x, player_y,
	output logic [1:0] direction,
	output logic win
);

        logic [6:0] next_x, next_y;

	logic up_prev, down_prev, left_prev, right_prev;
	logic up_rise, down_rise, left_rise, right_rise;
	logic req_valid;
	logic [1:0] req_dir;
	logic in_bounds;
	logic wall1;   // is the place we are moving into a wall?
	logic is_end1; // is the place we are moving into the end?
	logic wall2;
	logic is_end2;
	logic start;
	logic [6:0] pending_x, pending_y;
	logic [1:0] pending_dir;
	logic pending_move;

        logic up, down, left, right;
	//passes the direction the player wants into up, down, left and right
        assign up = key_pressed == 8'b00011101;
        assign down = key_pressed == 8'b00011011;
        assign left = key_pressed == 8'b00011100;
        assign right = key_pressed == 8'b00100011;

	assign up_rise = up & ~up_prev;
	assign down_rise = down & ~down_prev;
	assign left_rise = left & ~left_prev;
	assign right_rise = right & ~right_prev;

	assign req_valid = up_rise | down_rise | left_rise | right_rise;
	assign req_dir = up_rise ? 2'd0 : down_rise ? 2'd1 : left_rise ? 2'd2 : 2'd3;

	assign in_bounds = (req_dir == 2'd0) ? (player_y != 7'd0) :
	                   (req_dir == 2'd1) ? (player_y + 7'd1 < HEIGHT) :
	                   (req_dir == 2'd2) ? (player_x != 7'd0) :
	                                       (player_x + 7'd1 < WIDTH);

	assign next_x = !req_valid ? player_x :
	                (req_dir == 2'd2) ? player_x - 7'd1 :
	                (req_dir == 2'd3) ? player_x + 7'd1 : player_x;
	assign next_y = !req_valid ? player_y :
	                (req_dir == 2'd0) ? player_y - 7'd1 :
	                (req_dir == 2'd1) ? player_y + 7'd1 : player_y;

	// Look up the maze at the tile the player is trying to move into
	maze_design maze (
		.tile_column (pending_x),
		.tile_row    (pending_y),
		.wall        (wall1),
		.is_start    (), // We don't use this but have to pass something here
		.is_end      (is_end1)
	);

	maze2_design maze2 (
		.tile_column (pending_x),
		.tile_row (pending_y),
		.wall (wall2),
		.is_start (),
		.is_end (is_end2)
	);

	always_ff @(posedge clk) begin
		up_prev <= up;
		down_prev <= down;
		left_prev <= left;
		right_prev <= right;
		win <= 1'b0;
		if (reset || !enable) begin //when reset the player is put back to the start
			player_x <= START_X;
			player_y <= START_Y;
			direction <= 2'd3;

			pending_x <= START_X;
			pending_y <= START_Y;
			pending_dir <= 2'd3;
			pending_move <= 1'b0;
		end else if (pending_move) begin
			pending_move <= 1'b0;
			direction <= pending_dir;
			if(state == 3'b011) begin //checks maze1 when in maze1 
				if (!wall1) begin
					player_x <= pending_x;
					player_y <= pending_y;
				end
				if (is_end1) win <= 1'b1; //win goes high if the player is at the end
			end else if(state == 3'b100) begin //checks maze2 when in maze2
				if(!wall2) begin
					player_x <= pending_x;
					player_y <= pending_y;
				end
				if (is_end2) win <= 1'b1;
			end
		end else if (req_valid && !win && in_bounds && (state == 3'b011 || state == 3'b100)) begin
			pending_x <= next_x;
			pending_y <= next_y;
			pending_dir <= req_dir;
			pending_move <= 1'b1;
		end
	end

endmodule
