`timescale 1ns/1ps

module gamestate_tb;

    logic clk;
    logic [7:0] key_pressed;
    logic time_left;
    logic won;
    logic reset;
    logic [2:0] curr_state;
    logic [7:0] score;
    // Instantiate the device under test (DUT)
    gamestate dut (
        .clk(clk),
        .key_pressed(key_pressed),
        .time_left(timetime_left_up),
        .won(won),
        .reset(reset),
        .curr_state(curr_state),
        .score(score)
    );

    // Generate a clock with a period of 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        // Initialize inputs
        reset = 1;
        key_pressed = 8'b0;
        done = 0;
        won = 0;

        #10;
        reset = 0;

        // Test staying in start
        #10;

        // START -> NAME
        key_pressed = 8'b00000001;
        #10;

        

        // Stay in NAME without pressing enter
        key_pressed = 8'b00000010;
        #10;

        // NAME -> PLAYING
        key_pressed = 8'b00011100;
        #10;

        // Stay in PLAYING
        key_pressed = 8'b0;
        #20;

        // PLAYING -> WIN
        done = 1;
        won = 1;
        #10;

        // Stay in WIN
        done = 0;
        won = 0;
        #10;

        // WIN -> LEADERBOARD
        key_pressed = 8'b00000001;
        #10;

        // Stay in LEADERBOARD
        key_pressed = 8'b0;
        #10;

        // LEADERBOARD -> START
        key_pressed = 8'b00000001;
        #10;
        key_pressed = 8'b0;
        #10;

        // Test the losing path

        // START -> NAME
        key_pressed = 8'b00000001;
        #10;

        // NAME -> PLAYING
        key_pressed = 8'b00011100;
        #10;

        // Stay in PLAYING
        key_pressed = 8'b0;
        #10;

        // PLAYING -> LOSE
        done = 1;
        won = 0;
        #10;

        // Stay in LOSE
        done = 0;
        #10;

        // LOSE -> LEADERBOARD
        key_pressed = 8'b00000001;
        #10;

        // Stay in LEADERBOARD
        key_pressed = 8'b0;
        #10;

        // Test asynchronous reset
        #2;
        reset = 1;
        #10;
        reset = 0;

        #10;
        $finish;

    end

    initial begin
        $monitor("Time=%0t reset=%b key=%h done=%b won=%b state=%b",
                 $time, reset, key_pressed, done, won,
                 curr_state);
    end

endmodule
