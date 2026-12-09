module leaderboard_tb;

    logic clk = 0, reset = 1, save = 0, busy, done;
    logic [0:7][7:0] name, read_name;
    logic [6:0] time_taken, read_time;
    logic [3:0] read_index = 0;
    integer i;

    leaderboard dut (.*);

    always #5 clk = ~clk;

    // Prevent infinite simulation
    initial begin
        #10000;
        $fatal(1, "Simulation timed out");
    end

    // Add a score
    task add(input logic [0:7][7:0] n,
             input logic [6:0] t);

        @(negedge clk);
        name = n;
        time_taken = t;
        save = 1;

        @(negedge clk);
        save = 0;

        $display("Waiting for done: %s", n);

        wait (done == 1'b1);

        $display("Successfully added: %s", n);

        @(negedge clk);

    endtask

    // Display a leaderboard row
    task show(input logic [3:0] row);
        read_index = row;
        #1;
        $display("row %0d: %s %0d",
                 row, read_name, read_time);
    endtask

    initial begin
        name = '0;
        time_taken = 0;

        repeat (2) @(negedge clk);
        reset = 0;

        add("GARV    ", 50);
        add("KYRA    ", 30);
        add("CASS    ", 40);

        for (i = 0; i < 3; i = i + 1)
            show(i);

        add("EVEY    ", 10);

        for (i = 0; i < 2; i = i + 1)
            show(i);

        $finish;
    end

endmodule