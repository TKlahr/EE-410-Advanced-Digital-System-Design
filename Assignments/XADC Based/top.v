`timescale 1ns / 1ps

module top (
    input wire sys_clk,
    input wire rst_n,

    // Seven-segment display outputs
    output wire [6:0] seg,
    output wire digit_sel
);

    // System clock and reset signals
    wire clk_25m;
    wire locked;
    wire sys_rst_n;

    assign sys_rst_n = rst_n & locked;

    // XADC DRP signals
    wire [15:0] di_in;
    wire [6:0] daddr_in;
    wire den_in;
    wire dwe_in;
    wire drdy_out;
    wire [15:0] do_out;

    // Temperature measurement signals
    wire xadc_temp_en;
    wire [15:0] xadc_temp_data;
    wire [15:0] average_xadc_temp_data;
    wire [15:0] display_num;

    // Clocking Wizard IP
    clk_wiz_0 clock_gen (
        .clk_in1(sys_clk),
        .reset(~rst_n),
        .clk_out1(clk_25m),
        .locked(locked)
    );

    // XADC Wizard IP
    xadc_wiz_0 xadc_inst (
        .dclk_in(clk_25m),
        .reset_in(~sys_rst_n),
        .di_in(di_in),
        .daddr_in(daddr_in),
        .den_in(den_in),
        .dwe_in(dwe_in),
        .drdy_out(drdy_out),
        .do_out(do_out),
        .vp_in(1'b0),
        .vn_in(1'b0)
    );

    // XADC temperature capture
    xadc_capture capture_inst (
        .clk(clk_25m),
        .rst_n(sys_rst_n),
        .di_in(di_in),
        .daddr_in(daddr_in),
        .den_in(den_in),
        .dwe_in(dwe_in),
        .drdy_out(drdy_out),
        .do_out(do_out),
        .xadc_temp_en(xadc_temp_en),
        .xadc_temp_data(xadc_temp_data)
    );

    // 16-sample averaging filter
    average_16 average_inst (
        .clk(clk_25m),
        .rst_n(sys_rst_n),
        .xadc_temp_en(xadc_temp_en),
        .xadc_temp_data(xadc_temp_data),
        .average_xadc_temp_data(average_xadc_temp_data)
    );

    // Temperature conversion lookup table
    blk_mem_gen_0 rom_inst (
        .clka(clk_25m),
        .ena(sys_rst_n),
        .addra(average_xadc_temp_data),
        .douta(display_num)
    );

    // Seven-segment display controller
    seven_segment display_inst (
        .clk(clk_25m),
        .rst_n(sys_rst_n),
        .display_num(display_num),
        .seg(seg),
        .digit_sel(digit_sel)
    );

endmodule
