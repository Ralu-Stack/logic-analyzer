module tb_logic_analyzer;

    logic clk = 0, rst = 1, start = 0;
    logic [7:0] wires = 0;
    logic tx, done;
    logic [7:0] got, first;
    int errors = 0;
    int file;

    logic_analyzer #(.SAMPLE_DIV(2), .BAUD_DIV(4)) dut (.clk(clk), .rst(rst),
        .start(start), .wires(wires), .tx(tx), .done(done));

    always #5 clk = ~clk;

    always @(posedge clk) if(dut.tick) wires <= wires + 1;

    initial begin
        file = $fopen("capture.txt", "w");  // opening a file to save the bytes

        @(negedge clk) rst = 0;
        repeat(10) @(negedge clk);
        start = 1;                          // press start
        @(negedge clk) start = 0;

        for(int b = 0; b < 4096; b++) begin
            @(negedge tx);                  // a start bit begins
            repeat(2) @(negedge clk);        // middle of start bit
            for(int i = 0; i < 8; i++) begin
                repeat(4) @(negedge clk);   // jump a bit
                got[i] = tx;
            end
            $fdisplay(file,"%0d", got);     // save byte to the file
            if(b == 0) first = got;
            if(got != 8'(first + b)) errors++;
            if(b < 3) $display("byte %0d = %b", b, got);
        end

        $fclose(file);
        $display("trigger sample bit 0 = %b", first[0]);
        $display("received 4096 bytes, %0d errors", errors);
        $finish;
    end
    
endmodule