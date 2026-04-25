
`timescale 1ns / 1ps

module sobel_filter (
    input  wire       clk,             // 25MHz pixel clock
    input  wire       rst,
    
    input  wire [7:0] pixel_in,      // grayscale_data BRAM 
    input  wire       data_valid_in, // 'is_image_area'
    
    output reg  [7:0] pixel_out,     // 8-bit edge data (magnitude)
    output reg        data_valid_out 
);

    // 3x3 Pixel Window Registers
    reg [7:0] p11, p12, p13; 
    reg [7:0] p21, p22, p23; 
    reg [7:0] p31, p32, p33; 

    // Line buffer outputs
    wire [7:0] line1_out; 
    wire [7:0] line2_out; 
    
    // 1. Line Buffers 
    
    line_buffer #(.DATA_WIDTH(8), .LINE_WIDTH(320)) lb1 (
        .clk(clk),
        .en(data_valid_in),
        .data_in(pixel_in),
        .data_out(line1_out)
    );
    
    line_buffer #(.DATA_WIDTH(8), .LINE_WIDTH(320)) lb2 (
        .clk(clk),
        .en(data_valid_in),
        .data_in(line1_out),
        .data_out(line2_out)
    );
    
    //  2. 3x3 Window Logic 
    
    always @(posedge clk) begin
        if (rst) begin
            p11 <= 0; p12 <= 0; p13 <= 0;
            p21 <= 0; p22 <= 0; p23 <= 0;
            p31 <= 0; p32 <= 0; p33 <= 0;
        end else if (data_valid_in) begin
            p11 <= p12; p12 <= p13; p13 <= line2_out; 
            p21 <= p22; p22 <= p23; p23 <= line1_out;
            p31 <= p32; p32 <= p33; p33 <= pixel_in;
        end
    end
    
    //  3. Sobel Calculation Logic
    
    // Registers for pipeline
    reg signed [10:0] Gx, Gy;
    
    
    reg signed [10:0] abs_Gx;
    reg signed [10:0] abs_Gy;
    reg [11:0]        mag_sum;
    
    always @(posedge clk) begin
        if (rst) begin
            Gx <= 0;
            Gy <= 0;
            abs_Gx <= 0;
            abs_Gy <= 0;
            mag_sum <= 0;
            pixel_out <= 0;
        end else begin
        
           
            Gx <= ( $signed(p13) - $signed(p11) ) + 
                  ( ($signed(p23) - $signed(p21)) << 1 ) + 
                  ( $signed(p33) - $signed(p31) );
                  
            Gy <= ( $signed(p11) - $signed(p31) ) +
                  ( ($signed(p12) - $signed(p32)) << 1 ) +
                  ( $signed(p13) - $signed(p33) );
                  
            //Calculate Magnitude 
            
            abs_Gx <= (Gx < 0) ? -Gx : Gx;
            abs_Gy <= (Gy < 0) ? -Gy : Gy;
            
            // Sum and Clamp           
            mag_sum <= abs_Gx + abs_Gy;
            
            if (mag_sum > 255) begin
                pixel_out <= 8'hFF; 
            end else begin
                pixel_out <= mag_sum[7:0];
            end
        end
    end

    
    reg valid_pipe_1, valid_pipe_2, valid_pipe_3, valid_pipe_4;
    
    always @(posedge clk) begin
        if (rst) begin
            valid_pipe_1 <= 0;
            valid_pipe_2 <= 0;
            valid_pipe_3 <= 0;
            valid_pipe_4 <= 0;
            data_valid_out <= 0;
        end else begin
            valid_pipe_1 <= data_valid_in; // 3x3 window 
            valid_pipe_2 <= valid_pipe_1;  // Gx/Gy 
            valid_pipe_3 <= valid_pipe_2;  // abs_Gx/abs_Gy 
            valid_pipe_4 <= valid_pipe_3;  // mag_sum ke 
            data_valid_out <= valid_pipe_4; // Final valid signal for pixel_out
        end
    end
    
endmodule