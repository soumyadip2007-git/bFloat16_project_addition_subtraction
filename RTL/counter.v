`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 17:49:33
// Design Name: 
// Module Name: count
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


module mod_3_counter(
    input clk,rst,
    output reg [1:0]q
);

always@(posedge clk)
    if(rst)
        q<=0;
    else
        if(q==2)
            q<=0;
        else
            q<=q+1;
endmodule