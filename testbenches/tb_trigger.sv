module tb_trigger;

    logic clk = 0;
    logic rst = 1;
    logic tick = 1; // keep it simple: every clock is a picture
    logic sig = 1;  // wire already high at the start
    logic fire;

    trigger dut (.clk(clk), .rst(rst), .tick(tick), .sig(sig), .fire(fire));

    always #10 clk = ~clk;

    // remember a task is a reusable set of steps
    task snap(input logic value);
        sig = value;    // set wire
        #1; // wait a moment
        $display("sig=%b fire=%b", sig, fire);
        @(negedge clk);
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_trigger);

        repeat (2) @(negedge clk);
        rst = 0;

        snap(1);   // line 1
        snap(1);   // line 2
        snap(0);   // line 3
        snap(0);   // line 4
        snap(1);   // line 5
        snap(1);   // line 6
        snap(0);   // line 7
        snap(1);   // line 8
        $finish;
    end

endmodule