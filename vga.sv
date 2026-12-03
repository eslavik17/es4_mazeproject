// vga display code for Lab07
// Purpose: to create display used for maze project 

// Size of visible display is 640 by 480 pixels
// both synco pulses are active low

module vga(
    input logic clock_out,
    output logic hsync, 
    output logic vsync,
    output logic valid, // checks if within visible pixel range
    output logic [9:0] row_out,
    output logic [9:0] column_out
);

// Horizontal
// Local parameters to hold which parts of the display are visible
localparam logic [9:0] h_visible = 10'd640; //640 //pixels that can be seen
localparam logic [9:0] h_front = 10'd16; //16
localparam logic [9:0] h_sync = 10'd96; //96
localparam logic [9:0] h_back = 10'd48; //48 
localparam logic [9:0] h_total = h_visible + h_front + h_sync + h_back;
localparam logic [9:0] h_sync_start = h_visible + h_front;
localparam logic [9:0] h_sync_end = h_sync_start + h_sync;

// Vertical
localparam logic [9:0] v_front = 10'd10; //10
localparam logic [9:0] v_visible = 10'd480; //480
localparam logic [9:0] v_sync = 10'd2; //2
localparam logic [9:0] v_back = 10'd33; //33
localparam logic [9:0] v_total = v_visible + v_back + v_front + v_sync; 
localparam logic [9:0] v_sync_start = v_visible + v_front;
localparam logic [9:0] v_sync_end = v_sync_start + v_sync; 

// Set the initial placement
logic [9:0] column;
logic [9:0] row; 

always_ff @(posedge clock_out) begin // changed this to be clock_out to hopefully work
    if (column == h_total - 1) begin
        column <= 10'd0;
        row <= (row == v_total - 10'd1) ? 10'd0 : row + 10'd1; 
    end else begin
        column <= column + 10'd1;
    end 
end

assign hsync = ~((column >= h_sync_start) && (column < h_sync_end)); 
assign vsync = ~((row >= v_sync_start) && (row < v_sync_end));
assign valid = (column < h_visible) && (row < v_visible);

// Once values have been moved through to column and row then assign those
// to output
assign column_out = column;
assign row_out = row; 

endmodule 
