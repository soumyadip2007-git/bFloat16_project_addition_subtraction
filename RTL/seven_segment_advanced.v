module seven_segment_advanced #(
        parameter integer clk_freq = 100_000_000,
        parameter integer seven_segment_counter = 1000)(
    input  wire [15:0] in,
    input  wire clk,
    input  wire rst,
    input  wire [2:0] view_state, // 0: Res HEX, 1: Res Sci, 2: A HEX, 3: B HEX, 4: Add/Sub
    input  wire [1:0] counter_output,
    input  wire op,               // 0: Add, 1: Sub
    output reg  [0:6] seg,
    output reg  dp,
    output reg  [3:0] an,
    output wire [15:0] led
);

    assign led = in;

    // Symbol codes:
    // 0-15: hexadecimal digits
    // 16: minus
    // 17: blank
    // 18: I approximation
    // 19: n approximation
    // 20: F
    // 21: -1
    // 22: u

    reg [4:0] ones, tens, hundreds, thousands;
    reg [19:0] count;
    reg [1:0] digit_select;
    reg [4:0] selected_digit;

    wire [7:0] exp_field = in[14:7];
    wire [6:0] fraction  = in[6:0];

    wire is_zero      = (exp_field == 0 && fraction == 0);
    wire is_inf       = (exp_field == 8'hFF && fraction == 0);
    wire is_nan       = (exp_field == 8'hFF && fraction != 0);
    wire is_subnormal = (exp_field == 0 && fraction != 0);

    reg [7:0] exponent_mag;
    reg exponent_negative;

    // Calculate unbiased exponent magnitude and sign.
    always @(*) begin
        exponent_mag      = 0;
        exponent_negative = 0;

        if (is_subnormal) begin
            exponent_mag      = 8'd126;
            exponent_negative = 1'b1;
        end
        else if (exp_field != 0 && exp_field != 8'hFF) begin
            if (exp_field < 8'd127) begin
                exponent_mag      = 8'd127 - exp_field;
                exponent_negative = 1'b1;
            end
            else begin
                exponent_mag      = exp_field - 8'd127;
                exponent_negative = 1'b0;
            end
        end
    end

    // Display selection.
    always @(*) begin
        ones      = 0;
        tens      = 0;
        hundreds  = 0;
        thousands = 0;

        if (view_state == 3'd4) begin
            // Operation mode: "Add " (op=0) or "Sub " (op=1)
            thousands = op ? 5'd5  : 5'd10; // 'S' or 'A'
            hundreds  = op ? 5'd22 : 5'd13; // 'u' or 'd'
            tens      = op ? 5'd11 : 5'd13; // 'b' or 'd'
            ones      = 5'd17;              // blank
        end

        else if (view_state != 3'd0) begin
            // HEX mode (covers view_state 1: Result, 2: A, 3: B)
            ones      = {1'b0, in[3:0]};
            tens      = {1'b0, in[7:4]};
            hundreds  = {1'b0, in[11:8]};
            thousands = {1'b0, in[15:12]};
        end

        // Scientific mode (view_state == 3'd1)
        else if (is_zero) begin
            ones      = 0;
            tens      = 0;
            hundreds  = 0;
            thousands = in[15] ? 16 : 0;
        end

        else if (is_inf) begin
            ones      = 20;
            tens      = 19;
            hundreds  = 18;
            thousands = in[15] ? 16 : 17;
        end

        else if (is_nan) begin
            ones      = 19;
            tens      = 10;
            hundreds  = 19;
            thousands = 17;
        end

        else if (!counter_output) begin
            // Mantissa display: sign | 1. or 0. | fraction[6] | fraction[5]
            thousands = in[15] ? 16 : 17;
            hundreds  = (exp_field == 0) ? 0 : 1;
            tens      = {2'b00, fraction[6]};
            ones      = {2'b00, fraction[5]};
        end
        
        else if(counter_output==2'b01)
        begin
            thousands = {2'b00,fraction[4]};
            hundreds = {2'b00,fraction[3]};
            tens = {2'b00,fraction[2]};
            ones = {2'b00,fraction[1]};
        end
        
        else begin
            // Exponent mode: E, sign, tens, ones
            if (exponent_mag / 100) begin
                if (exponent_negative)
                    hundreds = 21;
                else
                    hundreds = 1;
            end
            else begin
                if (exponent_negative)
                    hundreds = 16;
                else
                    hundreds = 17;
            end
            ones      = exponent_mag % 10;
            tens      = (exponent_mag / 10) % 10;
            thousands = 14; // E
        end
    end

    // Refresh counter.
    always @(posedge clk) begin
        if (rst) begin
            count        <= 0;
            digit_select <= 0;
        end
        else begin
            if (count == clk_freq/seven_segment_counter -1) begin
                count        <= 0;
                digit_select <= digit_select + 1'b1;
            end
            else begin
                count <= count + 1'b1;
            end
        end
    end

    // Active-low digit enable.
    always @(*) begin
        case (digit_select)
            2'b00: an = 4'b1110; // ones
            2'b01: an = 4'b1101; // tens
            2'b10: an = 4'b1011; // hundreds
            2'b11: an = 4'b0111; // thousands, leftmost
            default: an = 4'b1111;
        endcase
    end

    // Select active digit.
    always @(*) begin
        case (digit_select)
            2'b00: selected_digit = ones;
            2'b01: selected_digit = tens;
            2'b10: selected_digit = hundreds;
            2'b11: selected_digit = thousands;
            default: selected_digit = 17;
        endcase
    end

    // Active-low seven-segment decoder: {a,b,c,d,e,f,g}.
    always @(*) begin
        case (selected_digit)
            0:  seg = 7'b0000001;
            1:  seg = 7'b1001111;
            2:  seg = 7'b0010010;
            3:  seg = 7'b0000110;
            4:  seg = 7'b1001100;
            5:  seg = 7'b0100100; // S / 5
            6:  seg = 7'b0100000;
            7:  seg = 7'b0001111;
            8:  seg = 7'b0000000;
            9:  seg = 7'b0000100;
            10: seg = 7'b0001000; // A
            11: seg = 7'b1100000; // b
            12: seg = 7'b0110001; // C
            13: seg = 7'b1000010; // d
            14: seg = 7'b0110000; // E
            15: seg = 7'b0111000; // F
            16: seg = 7'b1111110; // minus
            17: seg = 7'b1111111; // blank
            18: seg = 7'b1001111; // I approximation
            19: seg = 7'b1101010; // n approximation
            20: seg = 7'b0111000; // F
            21: seg = 7'b1001110; // -1
            22: seg = 7'b1100011; // u
            default: seg = 7'b1111111;
        endcase
    end

    // Decimal point: active-low.
    always @(*) begin
        dp = 1'b1;

        if ((view_state == 3'd0) && !counter_output &&
            !is_zero && !is_inf && !is_nan &&
            digit_select == 2'b10)
            dp = 1'b0;
    end

endmodule