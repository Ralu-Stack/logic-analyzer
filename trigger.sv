module trigger(
    input logic clk,    // the 50 million/sec clock
    input logic rst,
    input logic tick,   // take a picture (from rate_div.sv)
    input logic sig,    // wire we're watching
    output logic fire   // it happened!
);

    logic prev;     // what sig was at the last picture

    always_ff @(posedge clk) begin
        if(rst) prev <= 1;
        else if(tick) prev <= sig;
    end

    assign fire = tick && ~prev && sig;

endmodule