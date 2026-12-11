// block_sprite.sv
// Creates the block character to overlay on the lost block title screen

module block_sprite #(
    parameter logic [9:0] block_top   = 10'd352,  // top of the block (tile row 44 * 8)
    parameter logic [9:0] block_left  = 10'd24,   // leftmost x (tile column 3 * 8)
    parameter logic [9:0] block_right = 10'd504,  // rightmost x (616 - 112 wide)
    parameter logic [9:0] speed       = 10'd2,    // pixels moved per step
    parameter int         frame       = 1         // move once every "frame" frames
) (
    input  logic       clk,      // same clock as the vga module
    input  logic       vsync,    // vsync from the vga module (vsync_c)
    input  logic [9:0] x,        // pixel x (col_top)
    input  logic [9:0] y,        // pixel y (row_top)
    input  logic       active,   // inside visible area (valid_top)
    output logic [5:0] rgb,
    output logic       hit       // high where the block is drawn
);
    
    localparam logic [9:0] W = 10'd112;
    localparam logic [9:0] H = 10'd96;

    logic [9:0] x_pos     = block_left;   // constant init, so Yosys accepts it
    logic       direction = 1'b0;         // 0 = moving right, 1 = moving left
    logic       vsync_q   = 1'b0;
    logic [5:0] frame_cnt = 6'd0;
    logic       tick;

    assign tick = vsync && !vsync_q;      // one pulse per frame, during blanking

    always_ff @(posedge clk) begin
        vsync_q <= vsync;
        if (tick) begin
            if (frame_cnt == 6'(frame - 1)) begin
                frame_cnt <= 6'd0;
                if (!direction) begin
                    if (x_pos + speed >= block_right) begin
                        x_pos     <= block_right;
                        direction <= 1'b1;
                    end else begin
                        x_pos <= x_pos + speed;
                    end
                end else begin
                    if (x_pos <= block_left + speed) begin
                        x_pos     <= block_left;
                        direction <= 1'b0;
                    end else begin
                        x_pos <= x_pos - speed;
                    end
                end
            end else begin
                frame_cnt <= frame_cnt + 6'd1;
            end
        end
    end

    logic [9:0] sx, sy;
    logic [3:0] tcol, trow;
    logic       inside, hole;

    assign sx   = x - x_pos;              // pixel position inside the sprite
    assign sy   = y - block_top;
    assign tcol = sx[6:3];                // sprite tile column 0 through 13
    assign trow = sy[6:3];                // sprite tile row 0 through 11

    assign inside = (x >= x_pos)     && (x < x_pos + W) &&
                    (y >= block_top) && (y < block_top + H);

    // the eyes: tile rows 3..7, tile columns 5..7 and 10..12
    assign hole = (trow >= 4'd3 && trow <= 4'd7) &&
                  ((tcol >= 4'd5 && tcol <= 4'd7) || (tcol >= 4'd10 && tcol <= 4'd12));

    assign hit = active && inside && !hole;
    assign rgb = hit ? 6'b11_11_00 : 6'b00_00_00;   // yellow; eyes show the background
    
endmodule