module tb_uart_tx;
    logic clk = 0, rst = 1, start = 0;
    logic [7:0] data = 8'b10100101; // byte we're sending
    logic tx, busy;
    logic [7:0] got;    // computers version of the data

    uart_tx #(.DIV(4)) dut(.clk(clk), .rst(rst), .start(start), .data(data), .tx(tx), .busy(busy));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_uart_tx);

        @(negedge clk) rst = 0;
        @(negedge clk) start = 1;   // send it
        @(negedge clk) start = 0;

        repeat(2) @(negedge clk);
        $display("start bit = %b", tx);

        for(int i = 0; i < 8; i++) begin
            repeat(4) @(negedge clk);    // jump a whole bit
            got[i] = tx;
        end

        repeat(4) @(negedge clk);   // to stop bit
        $display("stop bit = %b", tx);

        $display("sent %b, got %b", data, got);
        if(data == got) $display("pass");
        else $display("fail");
        $finish;
    end

endmodule