`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2025 02:15:39 PM
// Design Name: 
// Module Name: vga_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module vga_controller(
input wire clk_100mhz, //clock of fpga 100MHz
input wire rst, 
output wire vga_h_sync, 
output wire vga_v_sync,
output wire vga_clk_25mhz, //clock of vga pixel
output wire video_on,
output wire [9:0] x_pixel,
output wire [9:0] y_pixel
    );
   //clock divider 100/4=25mhz
   reg [1:0] clk_div_reg = 0;
   always@(posedge clk_100mhz or posedge rst) begin
    if(rst)
        clk_div_reg <= 0;
    else
        clk_div_reg <= clk_div_reg + 1;
   end
   assign vga_clk_25mhz = clk_div_reg[1];
   //horizontal timing pixel total = 800
   localparam H_display = 640; //visible
   localparam H_front = 16;
   localparam H_sync = 96;
   localparam H_back = 48;
   localparam H_total = 800;
   //vertical timing pixel total = 525 
   localparam V_display = 480;
   localparam V_front = 10;
   localparam V_sync= 2;
   localparam V_back = 33;
   localparam V_total = 525;
   
   reg [9:0] h_count = 0;
   reg [9:0] v_count = 0;
   
   always@(posedge vga_clk_25mhz or posedge rst)begin
    if(rst)begin
        h_count <= 0;
        v_count <= 0;
    end else begin
        if(h_count == H_total -1 )begin
        h_count <= 0;
        if(v_count == V_total -1 )begin
        v_count <= 0;
        end else begin
        v_count <= v_count +1 ;
        end
        end else begin
        h_count <= h_count +1 ;
        end
    end
   end
   assign vga_h_sync= ~((h_count >= H_display+H_front) && (h_count < H_display + H_front + H_sync));
   
   assign vga_v_sync= ~((v_count >= V_display + V_front) && (v_count < V_display + V_front + V_sync));
   
   assign video_on = (h_count < H_display) && (v_count < V_display);
   
   assign x_pixel = h_count;
   assign y_pixel = v_count;
   
   
    
endmodule
