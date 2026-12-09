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

player_position player_pos(
        .clk(clk2),
        .reset(reset_player_pos),
        .enable(enable),
        .key_pressed(key_valid ? key_pressed : 8'b0),
        .player_x(player_x), .player_y(player_y),
        .direction(direction),
        .win(won)
);

logic [2:0] curr_screen;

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
logic [5:0] maze_rgb, start_rgb, lost_rgb, title_rgb, won_rgb, name_rgb, leader_rgb;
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
    .player_y(player_y)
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

leaderboard_screen my_leaderboard(
        .x(col_top),
        .y(row_top),
        .active(valid_top),
        .rgb(leader_rgb)
);
    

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
logic [7:0][6:0] hardcoded_name = { 7'd107, 7'd121, 7'd114, 7'd97, 7'd32, 7'd32, 7'd32, 7'd32 };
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

always_comb begin
        reset_player_pos = 1'b1;
        reset_player_pos = (curr_screen != 3'b011);
        reset_timer = 1'b1;
        is_timer_paused = 1'b1;
        rgb_top = 6'b000000;
        case (curr_screen)
                3'b000: rgb_top = title_r; // title
                3'b001: rgb_top = start_r; // start
                3'b010: begin
                        rgb_top = name_on ? 6'b111111 : name_r; // get_name
                end
                3'b011: begin
                        rgb_top = maze_r; // maze
                        reset_timer = 1'b0;
                        is_timer_paused = 1'b0;
                end
                3'b100: begin rgb_top = score_on ? 6'b111111 : won_r; end
                3'b101: rgb_top = lost_r;
                3'b110: rgb_top = leader_r; // leaderboard
                default: rgb_top = title_r;
        endcase
end

// Sync all vga inputs on a clock

logic [5:0] maze_r, start_r, lost_r, title_r, won_r, name_r, leader_r;
logic       name_on_r, score_on_r;

always_ff @(posedge clk2) begin
        maze_r     <= maze_rgb;
        start_r    <= start_rgb;
        lost_r     <= lost_rgb;
        title_r    <= title_rgb;
        won_r      <= won_rgb;
        name_r     <= name_rgb;
        leader_r   <= leader_rgb;
        name_on_r  <= name_on;
        score_on_r <= score_on;
        hsync_top <= hsync_c;
        vsync_top <= vsync_c; 
        {red, green, blue} <= rgb_top;
end

// // Move clock forwards
// always_ff @(posedge clk2) begin
    

// end

endmodule
