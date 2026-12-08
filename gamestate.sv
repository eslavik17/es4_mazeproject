module gamestate(
  input logic clk,
  input logic [7:0] key_pressed,
  input logic [6:0] time_left,
  input logic won,
  input logic reset,
  output logic [2:0] curr_state,
  output logic [6:0] score
);

  typedef enum logic [2:0] {title = 3'b000, start = 3'b001, name = 3'b010, playing = 3'b011, win = 3'b100, lose = 3'b101, leaderboard = 3'b110} statetype;
        statetype state, nextstate;

        always_ff@(posedge clk, posedge reset) begin
        if (reset) state <= start;
        else state <= nextstate;
        end

        always_comb begin
                nextstate = state;
                case(state)
                        title: if (key_pressed != 8'b0) nextstate = start;
                        start: if (key_pressed == 8'b00101001) nextstate = playing; 
                        name: if(key_pressed == 8'b00011100) nextstate = playing;

                        playing: if (won) begin nextstate = win; end else if (time_left == 7'b0) nextstate = lose;

                        win: if (key_pressed == 8'b00101001) nextstate = title;
                        lose: if (key_pressed == 8'b00110001) nextstate = title; else if (key_pressed == 8'b00110101) nextstate = start;
                        leaderboard: if (key_pressed != 8'b0) nextstate = start;
                        default: nextstate = title;
                        endcase
        end

        always_ff @(posedge clk, posedge reset) begin
                if (reset)                       score <= 7'b0;
                else if (state == start)         score <= 7'b0;      // clear for a new game
                else if (state == playing && won) score <= 7'd60 - time_left; // capture on win
        end

        assign curr_state = state;
endmodule
      
      
      
