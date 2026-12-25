module rate_div #(parameter DIV = 50)(
    input logic clk,    // 50 million/sec clock
    input logic rst,    // reset
    output logic tick   // take picture now
);

    logic [$clog2(DIV)-1:0] count;  // remembers point in count

    always_ff @(posedge clk) begin
        if(rst) count <= 0;
        else if(count >= (DIV - 1)) count <= 0;
        else count <= count + 1;
    end

    assign tick = (count == (DIV - 1));

endmodule
