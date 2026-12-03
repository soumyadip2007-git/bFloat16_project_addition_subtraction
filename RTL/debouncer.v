`timescale 1ns / 1ps

module debouncer #(
            parameter integer clk_freq=100_000_000,
            parameter integer counter = 100)(
    input  wire clk,
    input  wire rst,
    input  wire btn_in,
    output reg  btn_out
);

    reg [19:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count   <= 20'd0;
            btn_out <= 1'b0;
        end
        else if (btn_in == btn_out) begin
            count <= 20'd0;
        end
        else if (count == clk_freq/counter -1) begin
            btn_out <= ~btn_out;
            count   <= 20'd0;
        end
        else begin
            count <= count + 20'd1;
        end
    end

endmodule