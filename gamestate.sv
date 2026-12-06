module gamestate(
  input logic clk,
  input logic [7:0] key_pressed,
  input logic done,
  input logic won,
  input logic reset,
  output logic [2:0] curr_state
);

  typedef enum logic [2:0] {title = 3'b000, start = 3'b001, /*name = 3'b001*/, playing = 3'b010, win = 3'b011, lose = 3'b100, /*leaderboard = 3'b101*/} statetype;
  statetype state, nextstate;

  always_ff@(posedge clk, posedge reset) begin
    if (reset) state <= start;
    else state <= nextstate;
  end

  always_comb begin
    case(state)
      title: if (key_pressed != 8'b0) nexstate = start;
      else nextstate = title;
      start: if (key_pressed == 8'b00100000) nextstate = playing; 
      else nextstate = start;
      /*name: if(key_pressed == 8'b00011100) nextstate = playing; //goes to playing when enter is pressed
      else nextstate = name;*/
      playing: if(done && won) nextstate = win;
      else if(done && ~won) nextstate = lose;
      else nextstate = playing;
      win: if (key_pressed != 8'b0) nextstate = title;
      else nextstate = win;
      lose: if (key_pressed != 8'b01101110) nextstate = title;
      else if (key_pressed != 8'b01111001) nextstate = start;
      else nextstate = lose;
      /*leaderboard: if (key_pressed != 8'b0) nextstate = start;
      else nextstate = leaderboard;*/
      default: nextstate = start;
    endcase
  end

  assign curr_state = state;
endmodule
      
      
      
