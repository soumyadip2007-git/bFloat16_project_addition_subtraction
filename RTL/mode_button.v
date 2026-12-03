module mode_button(
    input clk, rst, btn_mode,
    output reg [2:0] view_state
);
    reg btn_mode_prev;
    wire btn_mode_pressed = (!btn_mode_prev) & btn_mode;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            btn_mode_prev <= 1'b0;
            view_state    <= 3'd0;
        end else begin
            btn_mode_prev <= btn_mode;
            if (btn_mode_pressed)
                view_state <= (view_state == 3'd4) ? 3'd0 : (view_state + 3'd1);
        end
    end
endmodule