`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 17:51:02
// Design Name: 
// Module Name: clock_divider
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


module clk_divider_1Hz #(
        parameter clk_freq = 100_000_000
        )(
    input clk,rst,
    output clk_1Hz
);
reg [40:0] counter;
reg clk_out;

always@(posedge clk)
begin
    if(rst)
        begin
            counter<=0;
            clk_out<=0;
        end
    else
        if(counter==clk_freq/2 -1)
            begin
                clk_out<=~clk_out;
                counter<=0;
            end
        else 
            counter<=counter+1;
end

assign clk_1Hz=clk_out;
endmodule