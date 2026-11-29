`timescale 1ns / 1ps

module xadc_capture (
    input wire clk,
    input wire rst_n,

    // XADC DRP interface
    output wire [15:0] di_in,
    output wire [6:0] daddr_in,
    output reg den_in,
    output wire dwe_in,
    input wire drdy_out,
    input wire [15:0] do_out,

    // Temperature data interface
    output reg xadc_temp_en,
    output reg [15:0] xadc_temp_data
);

    // Temperature register address and read-only operation
    assign daddr_in = 7'h00;
    assign di_in = 16'h0000;
    assign dwe_in = 1'b0;

    // Generate a 10 kHz read request from the 25 MHz clock
    reg [11:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 12'd0;
            den_in <= 1'b0;
        end
        else begin
            if (cnt == 12'd2499) begin
                cnt <= 12'd0;
                den_in <= 1'b1;
            end
            else begin
                cnt <= cnt + 1'b1;
                den_in <= 1'b0;
            end
        end
    end

    // Capture temperature data when the XADC is ready
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            xadc_temp_data <= 16'd0;
            xadc_temp_en <= 1'b0;
        end
        else begin
            xadc_temp_en <= 1'b0;

            if (drdy_out) begin
                xadc_temp_data <= do_out;
                xadc_temp_en <= 1'b1;
            end
        end
    end

endmodule
