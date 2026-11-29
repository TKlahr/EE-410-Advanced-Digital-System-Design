`timescale 1ns / 1ps

module seven_segment (
    input wire clk,
    input wire rst_n,
    input wire [15:0] display_num,

    output reg [6:0] seg,
    output reg digit_sel
);

    // Counter for display refresh
    reg [14:0] refresh_cnt;
    reg [3:0] digit;

    // Alternate between digits every 1 ms
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            refresh_cnt <= 15'd0;
            digit_sel <= 1'b0;
        end
        else if (refresh_cnt == 15'd24999) begin
            refresh_cnt <= 15'd0;
            digit_sel <= ~digit_sel;
        end
        else begin
            refresh_cnt <= refresh_cnt + 1'b1;
        end
    end

    // Select the tens or ones digit
    always @(*) begin
        if (digit_sel)
            digit = display_num[15:12];
        else
            digit = display_num[11:8];
    end

    // BCD to seven-segment decoder
    // Segment order: {G,F,E,D,C,B,A}
    always @(*) begin
        if (!rst_n)
            seg = 7'b0000000;
        else begin
            case (digit)
                4'd0: seg = 7'b0111111;
                4'd1: seg = 7'b0000110;
                4'd2: seg = 7'b1011011;
                4'd3: seg = 7'b1001111;
                4'd4: seg = 7'b1100110;
                4'd5: seg = 7'b1101101;
                4'd6: seg = 7'b1111101;
                4'd7: seg = 7'b0000111;
                4'd8: seg = 7'b1111111;
                4'd9: seg = 7'b1101111;
                default: seg = 7'b0000000;
            endcase
        end
    end

endmodule
