module gamestate(
        input logic clk,
        input logic [7:0] key_pressed,
        input logic [6:0] time_left,
        input logic won,
        input logic reset,
        output logic reset_timer,
        output logic [2:0] curr_state,
        output logic [6:0] score1,
        output logic [6:0] score2
);

  typedef enum logic [2:0] {title = 3'b000, start = 3'b001, name = 3'b010, maze1 = 3'b011, maze2 = 3'b100, win = 3'b101, lose = 3'b110, leaderboard = 3'b111} statetype;
        statetype state, nextstate;

        always_ff@(posedge clk, posedge reset) begin
        if (reset) state <= start;
        else state <= nextstate;
        end

        logic reset_timer_now;

        always_comb begin
                nextstate = state;
                reset_timer_now = state != 3'b011 && state != 3'b100;
                case(state)
                        title: if (key_pressed != 8'b0) nextstate = start; //any key -> start
                        start: if (key_pressed == 8'b00101001) nextstate = name; //space -> enter name screen
                        name: if(key_pressed == 8'b01011010) nextstate = maze1; //enter -> maze 1
                        maze1: if (won) begin nextstate = maze2; reset_timer_now = 1'b1; end else if (time_left == 7'b0) nextstate = lose;
                        maze2: if (won) begin nextstate = win; end else if (time_left == 7'b0) nextstate = lose;
                        win: if (key_pressed == 8'b00101001) nextstate = leaderboard; //space ->
                        lose: if (key_pressed == 8'b00110001) nextstate = title; else if (key_pressed == 8'b00110101) nextstate = start; //n->title, y->start
                        leaderboard: if (key_pressed == 8'h5A) nextstate = title;   // Enter -> title
                        default: nextstate = title;
                        endcase
        end

        always_ff @(posedge clk) begin
                if (reset) begin                score1 <= 7'b0; score2 <= 7'b0; end
                else if (state == start) begin  score1 <= 7'b0; score2 <= 7'b0; end      // clear for a new game
                else if (state == maze1 && won) score1 <= 7'd45 - time_left; // capture on win
                else if (state == maze2 && won) score2 <=  7'd45 - time_left; //capture second score on win

                reset_timer <= reset_timer_now;
        end

        assign curr_state = state;
endmodule
      
      
      
