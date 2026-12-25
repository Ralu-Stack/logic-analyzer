module tb_capture_ram;

    logic clk = 0;
    logic we = 0;
    logic [11:0] waddr = 0, raddr = 0;
    logic [7:0] wdata = 0;
    logic [7:0] rdata;

    capture_ram dut(.clk(clk), .we(we), .waddr(waddr), .wdata(wdata), .raddr(raddr), .rdata(rdata));

    always #10 clk = ~clk;

    initial begin
        // 42 into box 0
        @(negedge clk); we = 1; waddr = 0; wdata = 42;
        // 99 into box 1
        @(negedge clk); waddr = 1; wdata = 99;
        // turn off we but still try writing
        @(negedge clk); we = 0; waddr = 0; wdata = 7;
        // read box 0
        @(negedge clk); raddr = 0;
        @(negedge clk); $display("box 0 = %0d", rdata);
        // read box 1
        raddr = 1;
        @(negedge clk); $display("box 1 = %0d", rdata);
        $finish;
    end

endmodule