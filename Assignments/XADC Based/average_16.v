`timescale 1ns / 1ps

module average_16 (
    input wire clk,
    input wire rst_n,
    input wire xadc_temp_en,
    input wire [15:0] xadc_temp_data,

    output wire [15:0] average_xadc_temp_data
);

    // Store the 16 most recent temperature readings
    reg [15:0] samples [0:15];

    // Running sum of the 16 samples
    reg [19:0] sum;

    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum <= 20'd0;

            for (i = 0; i < 16; i = i + 1)
                samples[i] <= 16'd0;
        end
        else if (xadc_temp_en) begin

            // Remove the oldest sample and add the newest
            sum <= sum - samples[15] + xadc_temp_data;

            // Shift previous samples
            for (i = 15; i > 0; i = i - 1)
                samples[i] <= samples[i-1];

            // Store the newest sample
            samples[0] <= xadc_temp_data;
        end
    end

    // Divide the sum by 16
    assign average_xadc_temp_data = sum[19:4];

endmodule
