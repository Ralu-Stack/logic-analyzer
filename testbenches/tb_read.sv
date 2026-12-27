module tb_read;

    logic clk = 0, rst = 1, go = 0;
    logic busy, send, tx;
    logic [11:0] raddr;
    logic [7:0] rdata, got;
    int errors = 0;

    // memory -> read -> UART sender
    capture_ram ram(.clk(clk), .we(1'b0), .waddr(12'd0), .wdata(8'd0),
    .raddr(raddr), .rdata(rdata));
    read rd(.clk(clk), .rst(rst), .go(go), .busy(busy), .raddr(raddr), .send(send));
    uart_tx #(.DIV(4)) sender(.clk(clk), .rst(rst), .start(send), .data(rdata),
    .tx(tx), .busy(busy)); 

    always #5 clk = ~clk;

    initial begin
        // fill mem with known pattern
        for(int b = 0; b < 4096; b++) ram.mem[b] = b*7;

        @(negedge clk) rst = 0;
        @(negedge clk) go = 1;  // done, start sending

        for(int b = 0; b < 4096; b++) begin
            @(negedge tx);
            repeat(2) @(negedge clk);   // middle of start bit
            for(int i = 0; i < 8; i++) begin
                repeat(4) @(negedge clk);   // jump a bit
                got[i] = tx;
            end
            if(got != 8'(b*7)) errors++;    // counting mistakes here
            if(b<3) $display("box %0d: expected %0d, got %0d", b, 8'(b*7), got);
        end

        repeat(100) @(negedge clk);
        $display("sent 4096 bytes, %0d errors", errors);
        $finish;
    end

endmodule