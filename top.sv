// top.sv for Lab07
// attempting to implement the maze on the vga display

module top(
    input logic clk,
    input logic ps2_clk,
    input logic ps2_data,
    // input logic start_btn, (will eventually need)
    output logic [1:0] red,
    output logic [1:0] green,
    output logic [1:0] blue,
    output logic hsync_top,
    output logic vsync_top,
    output logic pix_clk, // the output clock
    output logic tens_digit_on,
    output logic ones_digit_on,
    output logic [6:0] segments
);

// Get the key pressed from the keyboard
logic reset = 1'b0;
logic [7:0] key_pressed;
logic key_valid;

character_input my_char_input(
        .game_clk(clk2),
        .reset(reset),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .character(key_pressed),
        .valid(key_valid)
);

// Timer logic and variables

logic reset_timer, is_timer_paused;
logic [6:0] time_left;

timer countdown(
        .reset(reset_timer),
        .is_paused(is_timer_paused),
        .tens_digit_on(tens_digit_on),
        .ones_digit_on(ones_digit_on),
        .segments(segments),
        .time_left(time_left)
);

// Player position logic and variables

logic enable = 1'b1;
logic [6:0] player_x, player_y;
logic [1:0] direction;
logic reset_player_pos, won;
logic [2:0] curr_screen;

player_position player_pos(
        .clk(clk2),
        .reset(reset_player_pos),
        .enable(enable),
        .key_pressed(key_valid ? key_pressed : 8'b0),
        .state(curr_screen),
        .player_x(player_x), .player_y(player_y),
        .direction(direction),
        .win(won)
);

logic [6:0] score;

gamestate game_manager(
        .clk(clk2),
        .key_pressed(key_valid ? key_pressed : 8'b0),
        .time_left(time_left),
        .won(won),
        .reset(reset),
        .curr_state(curr_screen),
        .score(score)
);

// the source of truth for the colors displayed at the current pixel
logic [5:0] rgb_top;

// Creating an instance of the vga module
logic hsync_c, vsync_c, valid_top;
logic [9:0] row_top, col_top;

// Declaring logic needed for clock
logic clk2;
logic pll_locked;
logic clock_out; 

// These 6 bit rgbs hold the color of the current pixel for each of our screens
logic [5:0] maze_rgb, maze2_rgb, start_rgb, lost_rgb, title_rgb, won_rgb, name_rgb, leader_rgb;
// logic show_start = 1'b1; // this makes it start on the start screen
logic show_lost = 1'b1; // temporarily making this the first on that comes up 
// for testing purposes


// Add an instance of pll to drive the pixel clock
mypll pll (
    .clock_in   (clk),
    .clock_out   (pix_clk), 
    .locked (pll_locked),
    .global_clock (clk2)
); 

// An instance of the vga display 
vga vga_i (
    .clock_out  (clk2),
    // should have an input as a color Connor says 
    .hsync (hsync_c),
    .vsync (vsync_c),
    .valid (valid_top),
    .row_out  (row_top),
    .column_out  (col_top)
);

// Instance to generate the maze 
maze_gen #(.tile_shift(4)) pat (
    .valid (valid_top),
    .row (row_top),
    .column (col_top),
    .color (maze_rgb),
    .player_x(player_x),
    .player_y(player_y),
    .state(curr_screen)
);

start_screen my_start (
    .x (col_top),
    .y (row_top),
    .active (valid_top),
    .rgb (start_rgb)
); 

lost_screen my_lost (
    .x (col_top),
    .y (row_top),
    .active (valid_top),
    .rgb (lost_rgb)
);

name_gen my_title (
        .x(col_top),
        .y(row_top),
        .active(valid_top),
        .rgb(title_rgb)
);

won_screen my_won (
        .clk(clk2),
        .x(col_top),
        .y(row_top),
        .active(valid_top),
        .rgb(won_rgb)
);

get_name_screen my_get_name (
        .x(col_top),
        .y(row_top),
        .active(valid_top),
        .rgb(name_rgb)
);

leaderboard_screen my_leaderboard_screen(
        .x(col_top),
        .y(row_top),
        .active(valid_top),
        .rgb(leader_rgb)
);

// maze2_gen #(.tile_shift(4)) my_maze2(
//         .valid (valid_top),
//         .row (row_top),
//         .column (col_top),
//         .color (maze2_rgb),
//         .player_x(player_x),
//         .player_y(player_y)
// );
// This displays the score text (ex: "30s")
logic score_on;

score_text my_score (
        .clk(clk2),
        .x(col_top),
        .y(row_top),
        .score(score),
        .on(score_on)
);

// Get the name from the user based on their key presses
logic [3:0] name_len;
logic [7:0][6:0] player_name;
logic is_name_done;

get_name #(.MAX_LEN(8)) nametag (
        .clk(clk2),
        .reset(curr_screen == 3'b001),
        .key_scan_code(key_pressed),
        .key_valid(key_valid && curr_screen == 3'b010),
        .len(name_len),
        .done(is_name_done),
        .name(player_name)
);

logic name_on;

text_display #(.corner_x(60), .corner_y(330), .num_chars(8)) my_name (
        .clk(clk2),
        .x(col_top),
        .y(row_top),
        .text(player_name),
        .on(name_on)
);

logic save_score;
logic leaderboard_busy, leaderboard_done;

logic [3:0] read_index;
logic [7:0][7:0] read_name;
logic [6:0] read_time;

logic [7:0][7:0] leaderboard_name;
logic [7:0][6:0] display_name;

logic [2:0] prev_screen = 3'b000;

// Reset only the leaderboard at startup
logic leaderboard_reset = 1'b1;
logic [3:0] lb_reset_count = 4'd0;

always_ff @(posedge clk2) begin
    if (lb_reset_count == 4'd15)
        leaderboard_reset <= 1'b0;
    else
        lb_reset_count <= lb_reset_count + 1'b1;
end

// Save once when entering the win screen
always_ff @(posedge clk2) begin
    if (leaderboard_reset)
        prev_screen <= 3'b000;
    else
        prev_screen <= curr_screen;
end

assign save_score = !leaderboard_reset &&
                    (curr_screen == 3'b100) &&
                    (prev_screen != 3'b100);

// Convert 7-bit ASCII to 8-bit ASCII for storage
// Convert 8-bit ASCII back to 7-bit for display

always_comb begin
    for (int i = 0; i < 8; i = i + 1) begin
        leaderboard_name[i] = {1'b0, player_name[7-i]};
        display_name[7-i] = read_name[i][6:0];
    end
end

//storage module
leaderboard #(
    .ENTRIES(10),
    .NAME_LEN(8)
) my_leaderboard (
    .clk(clk2),
    .reset(leaderboard_reset),
    .save(save_score),
    .name(leaderboard_name),
    .time_taken(score),
    .read_index(read_index),
    .read_name(read_name),
    .read_time(read_time),
    .busy(leaderboard_busy),
    .done(leaderboard_done)
);

logic lb_page = 1'b0;
logic key_valid_prev = 1'b0;

always_ff @(posedge clk2) begin
    key_valid_prev <= key_valid;
    if (curr_screen == 3'b110 && key_valid && !key_valid_prev) begin
        if (key_pressed == 8'h6B) lb_page <= 1'b0;  // left arrow
        if (key_pressed == 8'h74) lb_page <= 1'b1;  // right arrow
    end
end

localparam logic [9:0] LB_NAME_X = 10'd112;
localparam logic [9:0] LB_TIME_X = 10'd454;
localparam logic [9:0] LB_TEXT_H = 10'd43;
localparam logic [9:0] LB_RANK_X = 10'd40;

logic [9:0] lb_row_start;
logic [3:0] row_slot;      // 0-4, which of the five drawn rows
logic [3:0] lb_rank;       // 1-10, the number shown on the left

// Pick which drawn row we are in, its text start, and the entry to read.
always_comb begin
    row_slot = 4'd15;
    lb_row_start = 10'd0;
    if (row_top >= 10'd99 && row_top < 10'd154) begin
        row_slot = 4'd0;  lb_row_start = 10'd105;
    end else if (row_top >= 10'd165 && row_top < 10'd220) begin
        row_slot = 4'd1;  lb_row_start = 10'd171;
    end else if (row_top >= 10'd231 && row_top < 10'd286) begin
        row_slot = 4'd2;  lb_row_start = 10'd237;
    end else if (row_top >= 10'd297 && row_top < 10'd352) begin
        row_slot = 4'd3;  lb_row_start = 10'd303;
    end else if (row_top >= 10'd374 && row_top < 10'd429) begin
        row_slot = 4'd4;  lb_row_start = 10'd380;
    end
end

// page 0 -> entries 0-4, page 1 -> entries 5-9
assign read_index = (row_slot < 4'd5) ? (row_slot + (lb_page ? 4'd5 : 4'd0)) : 4'd15;
// rank shown to the user is one more than the entry number
assign lb_rank = read_index + 4'd1;

logic [3:0] lb_ones, lb_tens;
logic [2:0][6:0] lb_score_ascii;

dddd lb_split (
    .num(read_time),
    .ones_digit(lb_ones),
    .tens_digit(lb_tens)
);

// Rank number on the left: "1 " to "10"
logic [1:0][6:0] lb_rank_ascii;
always_comb begin
    if (lb_rank >= 4'd10)
        lb_rank_ascii = {7'd49, 7'd48};        // "10"
    else
        lb_rank_ascii = {7'd48 + 7'(lb_rank), 7'd32}; // digit then space
end

logic [9:0] lb_rank_x;
logic [11:0] lb_dr;
assign lb_dr = 12'(col_top) - 12'(LB_RANK_X) + 12'd3;
assign lb_rank_x = 10'((lb_dr * 12'd3) >> 1);

logic lb_rank_on;
text_display #(
    .corner_x(10'd0),
    .corner_y(10'd0),
    .num_chars(4'd2)
) lb_rank_renderer (
    .clk(clk2),
    .x(lb_rank_x),
    .y(lb_y),
    .text(lb_rank_ascii),
    .on(lb_rank_on)
);

// Scaling inputs for the text renderers.
// text_display draws 64x64 characters. Multiplying by 3/2 shrinks them to about 43 px.
logic [9:0] lb_x, lb_y, lb_time_x;
logic lb_name_on, lb_score_on, leaderboard_text_on;

logic [11:0] lb_dx, lb_dt, lb_dy;
assign lb_dx = 12'(col_top) - 12'(LB_NAME_X) + 12'd3;
assign lb_dt = 12'(col_top) - 12'(LB_TIME_X) + 12'd3;
assign lb_dy = 12'(row_top) - 12'(lb_row_start);

assign lb_x      = 10'((lb_dx * 12'd3) >> 1);
assign lb_time_x = 10'((lb_dt * 12'd3) >> 1);
assign lb_y      = 10'((lb_dy * 12'd3) >> 1);

always_comb begin
    if (read_time == 7'h7F)
        lb_score_ascii = {7'd45, 7'd45, 7'd32};
    else
        lb_score_ascii = {
            7'd48 + 7'(lb_tens),
            7'd48 + 7'(lb_ones),
            7'd115
        };
end

text_display #(
    .corner_x(10'd0),
    .corner_y(10'd0),
    .num_chars(4'd8)
) lb_name_renderer (
    .clk(clk2),
    .x(lb_x),
    .y(lb_y),
    .text(display_name),
    .on(lb_name_on)
);

text_display #(
    .corner_x(10'd0),
    .corner_y(10'd0),
    .num_chars(4'd3)
) lb_time_renderer (
    .clk(clk2),
    .x(lb_time_x),
    .y(lb_y),
    .text(lb_score_ascii),
    .on(lb_score_on)
);

assign leaderboard_text_on =
    valid_top &&
    (row_slot < 4'd5) &&
    (row_top >= lb_row_start) && (row_top < lb_row_start + LB_TEXT_H) &&
    (
        (lb_rank_on  && col_top >= LB_RANK_X && col_top < LB_NAME_X)
        ||
        (lb_name_on  && col_top >= LB_NAME_X && col_top < LB_TIME_X)
        ||
        (lb_score_on && col_top >= LB_TIME_X && col_top < LB_TIME_X + 10'd128)
    );



// Stay on the start screen until space is pressed
// No start button currently implemented so this is commented out for now
/*
always_ff @(posedge clk2) begin
    if(start_btn) show_start <= 1'b0; 
end
*/ 

// Set color ouput signal to start screen display unless the show_start
// logic changes to 0. 
// may need to eventually encode the screens with multiple bits 
// assign rgb_top = show_start ? start_rgb: maze_rgb;

// Sync all vga inputs on a clock

logic [5:0] maze_r, maze2_r, start_r, lost_r, title_r, won_r, name_r, leader_r;
logic name_on_r, score_on_r;

always_ff @(posedge clk2) begin
        maze_r <= maze_rgb;
        maze2_r <= maze2_rgb;
        start_r <= start_rgb;
        lost_r <= lost_rgb;
        title_r <= title_rgb;
        won_r <= won_rgb;
        name_r <= name_rgb;
        leader_r <= leader_rgb;
        name_on_r  <= name_on;
        score_on_r <= score_on;
        hsync_top <= hsync_c;
        vsync_top <= vsync_c; 
        {red, green, blue} <= rgb_top;
        // Attempting to move the sprite
        block_r     <= block_rgb;
        block_hit_r <= block_hit;
end

logic [2:0] prev_state;

always_ff @(posedge clk) begin
        prev_state <= curr_screen;
end

always_comb begin
        reset_player_pos = (curr_screen != 3'b011 && curr_screen != 3'b100) || (curr_screen == 3'b100 && prev_screen != 3'b100);
        reset_timer = (curr_screen != 3'b011 && curr_screen != 3'b100) || (curr_screen == 3'b100 && prev_screen != 3'b100); //timer needs to go to 60 before maze 2 and count down
        is_timer_paused = 1'b1;
        rgb_top = 6'b000000;
        case (curr_screen)
                //3'b000: rgb_top = title_r; // title
                // Changed this to attempt to move the block 
                3'b000: rgb_top = block_hit_r ? block_r : title_r;  
                3'b001: rgb_top = start_r; // start
                3'b010: begin
                        rgb_top = name_on ? 6'b111111 : name_r; // get_name
                end
                3'b011: begin
                        rgb_top = maze_r; // maze
                        reset_timer = 1'b0;
                        is_timer_paused = 1'b0;
                end
                3'b100: begin 
                        rgb_top = maze_r;
                        //reset_timer = 1'b0;
                        is_timer_paused = 1'b0;
                end
                3'b101: begin rgb_top = score_on ? 6'b111111 : won_r; end
                3'b110: rgb_top = lost_r;
                3'b111: begin rgb_top = leaderboard_text_on ? 6'b111111 : leader_r; end
                default: rgb_top = title_r;
        endcase
end

// Attempting to move the sprite 
logic [5:0] block_rgb, block_r;
logic       block_hit, block_hit_r;

block_sprite my_block (
    .clk    (clk2),
    .vsync  (vsync_c),
    .x      (col_top),
    .y      (row_top),
    .active (valid_top),
    .rgb    (block_rgb),
    .hit    (block_hit)
);

endmodule
