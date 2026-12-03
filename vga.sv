// // vga display code for Lab07
// // Purpose: to create display used for maze project 

// // Size of visible display is 640 by 480 pixels
// // both synco pulses are active low

// module vga(
//     input logic clk,
//     output logic hsync, 
//     output logic vsync,
//     output logic valid, // checks if within visible pixel range
//     output logic [9:0] row_out,
//     output logic [9:0] column_out
// );

// // Horizontal
// // Local parameters to hold which parts of the display are visible
// localparam int h_total = 800; 
// localparam int h_visible = 640; //pixels that can be seen
// localparam int h_front = 16;
// localparam int h_sync = 96;
// localparam int h_back = 48;
// localparam int h_total = h_visible + h_front + h_sync + h_back;
// localparam int h_sync_start = h_visible + h_front;
// localparam int h_sync_end = h_sync_start + h_sync;

// // Vertical
// localparam int v_total = 525; 
// localparam int v_front = 10;
// localparam int v_visible = 480;
// localparam int v_sync = 2;
// localparam int v_back = 33;
// localparam int v_total = v_visible + v_back + v_front + v_sync; 
// localparam int v_sync_start = v_visible + v_front;
// localparam int v_sync_end = v_sync_start + v_sync; 

// // Set the initial placement
// logic [9:0] column = '0;
// logic [9:0] row = '0; 

// always_ff @(posedge clk) begin
//     if (column == h_total - 1) begin
//         column <= '0;
//         row <= (row == v_total -1) ? '0 : row 1'b1; 
//     end else begin
//         column <= column + 1'b1;
//     end 
// end

// assign hsync = ~((column >= h_sync_start) && (column < h_sync_end)); 
// assign vsync = ~((row >= v_sync_start) && (row < v_sync_end));
// assign valid = (column < h_visible) && (row < v_visible);
// // Once values have been moved through to column and row then assign those
// // to output
// assign column_out = column;
// assign row_out = row; 

// endmodule 
