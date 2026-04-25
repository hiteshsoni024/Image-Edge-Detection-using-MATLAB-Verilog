`timescale 1ns / 1ps

module vga_top (
    // --- System Inputs ---
    input  wire       clk_100mhz,
    input  wire       rst,

    // --- VGA Outputs ---
    output wire       vga_h_sync,
    output wire       vga_v_sync,
    output wire       vga_video_on,
    output wire [2:0] vga_r,
    output wire [2:0] vga_g,
    output wire [1:0] vga_b
);

    // --- Wires from VGA controller ---
    wire       vga_clk_25mhz;
    wire       video_on_internal;
    wire [9:0] x_pixel;
    wire [9:0] y_pixel;

    // --- Wires for BRAM ---
    wire [16:0] pixel_addr;
    wire [7:0]  grayscale_data; // Data from BRAM

    // --- Wires for Sobel Filter ---
    wire [7:0]  edge_data;       // Data from Sobel Filter
    wire        edge_data_valid; // Valid signal from Sobel Filter


    // ========================================================================
    // 1. Instantiate VGA Controller
    // ========================================================================
    vga_controller i_vga_controller (
        .clk_100mhz   (clk_100mhz),
        .rst          (rst),
        .vga_h_sync   (vga_h_sync),
        .vga_v_sync   (vga_v_sync),
        .vga_clk_25mhz(vga_clk_25mhz),
        .video_on     (video_on_internal),
        .x_pixel      (x_pixel),
        .y_pixel      (y_pixel)
    );

    assign vga_video_on = video_on_internal;


    // ========================================================================
    // 2. BRAM Address Logic (CENTERED IMAGE 320x240)
    // ========================================================================
    localparam H_START = 160; // (640 - 320) / 2
    localparam V_START = 120; // (480 - 240) / 2
    
    // Check if current pixel is within the image area
    wire is_image_area = (x_pixel >= H_START) && (x_pixel < (H_START + 320)) &&
                         (y_pixel >= V_START) && (y_pixel < (V_START + 240));
    
    // Calculate internal image coordinates (0-319, 0-239)
    wire [9:0] image_x = x_pixel - H_START;
    wire [9:0] image_y = y_pixel - V_START;

    // Convert to 1D address for BRAM
    assign pixel_addr = (image_y * 320) + image_x;


    // ========================================================================
    // 3. Instantiate BRAM (Image Memory)
    // ========================================================================
    Image_RAM i_bram (
        .clka  (vga_clk_25mhz),
        .ena   (is_image_area),  // Enable only when in image area
        .addra (pixel_addr),
        .douta (grayscale_data)  // Output goes to Sobel filter
    );


    // ========================================================================
    // 4. Instantiate Sobel Filter (Edge Detection)
    // ========================================================================
    sobel_filter i_sobel_filter (
        .clk            (vga_clk_25mhz),
        .rst            (rst),
        .pixel_in       (grayscale_data), // Input from BRAM
        .data_valid_in  (is_image_area),  // Valid when we are in image area
        .pixel_out      (edge_data),      // Output processed edge data
        .data_valid_out (edge_data_valid) // Output valid signal (delayed)
    );


    // ========================================================================
    // 5. Final Color Logic (Display Edge Data)
    // ========================================================================
    
    // Show pixel ONLY if video is on AND data from Sobel filter is valid
    wire show_pixel = video_on_internal && edge_data_valid;

    // Map 8-bit edge data to 3-3-2 RGB format for display
    // (Using top bits for maximum contrast)
    wire [2:0] gray_r = {edge_data[7:6], edge_data[7]};
    wire [2:0] gray_g = {edge_data[7:6], edge_data[7]};
    wire [1:0] gray_b = edge_data[7:6];
    
    // Final output assignment
    assign vga_r = show_pixel ? gray_r : 3'b000;
    assign vga_g = show_pixel ? gray_g : 3'b000;
    assign vga_b = show_pixel ? gray_b : 2'b00;

endmodule