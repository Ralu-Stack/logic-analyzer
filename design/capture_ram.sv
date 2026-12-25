module capture_ram(
    input logic clk,
    input logic we, // write enable
    input logic [11:0] waddr,   // which box to write to
    input logic [7:0] wdata, // the picture to save
    input logic [11:0] raddr, // which box to READ from
    output logic [7:0] rdata    // data in the box
);

    logic [7:0] mem [0:4095]; // 4096 boxes with 8 bits each

    always_ff @(posedge clk) begin
        if(we) mem[waddr] <= wdata; 
        rdata <= mem[raddr];
    end

endmodule