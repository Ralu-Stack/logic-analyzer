module tb_rate_div;

    logic clk = 0;
    logic rst = 1;
    logic tick;

    // plugging in the rate_div module, with DIV = 5
    rate_div #(.DIV(5)) dut (.clk(clk), .rst(rst), .tick(tick));

    always #10 clk = ~clk; // clk flips from 0 to 1 here

    initial begin
        $dumpfile("wave.vcd");  // recording wires for viewer
        $dumpvars(0, tb_rate_div);

        repeat (2) @(negedge clk);  // hold reset for 2 ticks
        rst = 0;    // let go of reset

        repeat(15) begin // watch 15 ticks
            $display("count=%0d tick=%b", dut.count, tick);
            @(negedge clk);
        end
        $finish;
    end

endmodule