module tb_capture_ctrl;
    logic clk = 0, rst = 1, start = 0, tick = 1, fire = 0;
    logic we, done;
    logic [11:0] waddr, raddr = 0;
    logic [7:0] data = 0, rdata;

    // two memory parts wired together
    capture_ctrl ctrl(.clk(clk), .rst(rst), .start(start), .tick(tick),
    .fire(fire), .we(we), .waddr(waddr), .done(done));
    
    capture_ram ram (.clk(clk), .we(we), .waddr(waddr), .wdata(data),
    .raddr(raddr), .rdata(rdata));

    always #5 clk = ~clk;
    always @(negedge clk) data <= data + 1;

    initial begin
        @(negedge clk) rst = 0; start = 1;  // getting ready
        @(negedge clk); start = 0;
        wait (data == 20);
        fire = 1;   // trigger
        $display("trigger fired when data = %0d", data);
        @(negedge clk); fire = 0;
        wait (done);    // waiting for all boxes
        @(negedge clk); raddr = 0;
        @(negedge clk); $display("box 0 = %0d", rdata);
        $finish;
    end
    
endmodule
