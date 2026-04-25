
// one pixel line (320 pixels) store .
`timescale 1ns / 1ps

module line_buffer #(
    parameter DATA_WIDTH = 8,   // 8-bit grayscale data
    parameter LINE_WIDTH = 320  // 320 pixels line
) (
    input  wire clk,
    input  wire en,            
    input  wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out
);
    
  
    reg [DATA_WIDTH-1:0] shift_reg [0:LINE_WIDTH-1];
    integer i;
    
    
    assign data_out = shift_reg[LINE_WIDTH-1];
    
    always @(posedge clk) begin
        if (en) begin
            
            shift_reg[0] <= data_in;
            
            
            for (i = 1; i < LINE_WIDTH; i = i + 1) begin
                shift_reg[i] <= shift_reg[i-1];
            end
        end
    end
endmodule