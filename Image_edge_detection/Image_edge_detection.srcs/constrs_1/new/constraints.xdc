## vga_top.xdc
## Constraints for the FPGA VGA Project (Basys3 board)

## Clock signal
# Board clock pin is W5
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk_100mhz]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk_100mhz]

## Reset Button
# Humne 'rst' port ko CPU reset button (btnC) se map kiya hai
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports rst]
## vga_video_on (Fix for Bitstream DRC error)
## We will use pin D17 (vgaGreen[3]) which is unused in our 3-bit design
set_property -dict { PACKAGE_PIN D17  IOSTANDARD LVCMOS33 } [get_ports vga_video_on]

## VGA Connector
# HSync and VSync
set_property -dict { PACKAGE_PIN P19  IOSTANDARD LVCMOS33 } [get_ports vga_h_sync]
set_property -dict { PACKAGE_PIN R19  IOSTANDARD LVCMOS33 } [get_ports vga_v_sync]

# VGA Red[2:0] (Aapke 3 bits)
set_property -dict { PACKAGE_PIN G19  IOSTANDARD LVCMOS33 } [get_ports {vga_r[0]}]
set_property -dict { PACKAGE_PIN H19  IOSTANDARD LVCMOS33 } [get_ports {vga_r[1]}]
set_property -dict { PACKAGE_PIN J19  IOSTANDARD LVCMOS33 } [get_ports {vga_r[2]}]

# VGA Green[2:0] (Aapke 3 bits)
set_property -dict { PACKAGE_PIN J17  IOSTANDARD LVCMOS33 } [get_ports {vga_g[0]}]
set_property -dict { PACKAGE_PIN H17  IOSTANDARD LVCMOS33 } [get_ports {vga_g[1]}]
set_property -dict { PACKAGE_PIN G17  IOSTANDARD LVCMOS33 } [get_ports {vga_g[2]}]

# VGA Blue[1:0] (Aapke 2 bits)
set_property -dict { PACKAGE_PIN N18  IOSTANDARD LVCMOS33 } [get_ports {vga_b[0]}]
set_property -dict { PACKAGE_PIN L18  IOSTANDARD LVCMOS33 } [get_ports {vga_b[1]}]

## Note: vga_video_on port ko connect karna zaroori nahi hai
## kyunki woh BRAM error ko fix karne ke liye use nahi hota.
## Asli outputs vga_r, vga_g, vga_b hain.


## Configuration options
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]