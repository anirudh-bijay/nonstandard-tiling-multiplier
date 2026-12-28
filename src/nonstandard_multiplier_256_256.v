`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: IIT Kanpur
// Engineer: Anirudh Cheriyachanaseri Bijay
// 
// Create Date: 30.10.2026 15:12:21
// Design Name: 
// Module Name: nonstandard_multiplier_256_256
// Project Name: slh-dsa
// Target Devices: 
// Tool Versions: Vivado 2025.2.1
// Description: 
// 
// Dependencies: 
//   standard_multiplier_120_136
//   dsp_multiplier_24_17
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module nonstandard_multiplier_256_256 #(
    localparam AW = 256,
    localparam BW = 256,
    localparam PW = AW + BW,
    localparam NCOLS = PW / 24 + (PW % 24 != 0),
    localparam NTERMS = 9
)(
    input [AW - 1 : 0] a,
    input [BW - 1 : 0] b,
    input clk,
    input rst,
    output [PW - 1 : 0] sout,
    output [PW - 1 : 0] cout,
    output reg done
);
    /* 
     * a bits       b bits      shift
     * [135:0]      [119:0]     0
     * [119:0]      [255:120]   120
     * [255:136]    [135:0]     136
     * [255:120]    [255:136]   256
     * [135:120]    [135:120]   240
     */

    // 136 x 120 multipliers.
    wire [255 : 0] sout_136_120[0 : 3];
    wire [255 : 0] cout_136_120[0 : 3];
    wire [0 : 3] done_136_120;

    standard_multiplier_120_136 mul_0(
        .a(b[0 +: 120]), .b(a[0 +: 136]), .clk(clk), .rst(rst),
        .sout(sout_136_120[0]), .cout(cout_136_120[0]), .done(done_136_120[0])
    );

    standard_multiplier_120_136 mul_120(
        .a(a[0 +: 120]), .b(b[120 +: 136]), .clk(clk), .rst(rst),
        .sout(sout_136_120[1]), .cout(cout_136_120[1]), .done(done_136_120[1])
    );
    
    standard_multiplier_120_136 mul_136(
        .a(a[136 +: 120]), .b(b[0 +: 136]), .clk(clk), .rst(rst),
        .sout(sout_136_120[2]), .cout(cout_136_120[2]), .done(done_136_120[2])
    );

    standard_multiplier_120_136 mul_256(
        .a(b[136 +: 120]), .b(a[120 +: 136]), .clk(clk), .rst(rst),
        .sout(sout_136_120[3]), .cout(cout_136_120[3]), .done(done_136_120[3])
    );

    // 16 x 16 multiplier.
    wire [47 : 0] p16_wire;
    reg [47 : 0] p16;
    wire dsp16_sel = ~rst;

    dsp_multiplier_24_17 mul_240(
      .CLK(clk),                            // input wire CLK
      .SCLRP(rst),                          // input wire SCLRP
      .SEL(dsp16_sel),                      // input wire [0 : 0] SEL
      .A({9'b0, a[120 +: 16]}),             // input wire [24 : 0] A
      .B({2'b0, b[120 +: 16]}),             // input wire [17 : 0] B
      .P(p16_wire)                          // output wire [47 : 0] P
    );

    always @(posedge clk)
        p16 <= p16_wire;

    // Shifted partial products.
    wire [24 * NCOLS - 1 : 0] t[0 : NTERMS - 1];
    assign t[0] = sout_136_120[0];
    assign t[1] = cout_136_120[0];
    assign t[2] = {sout_136_120[1], 120'b0};
    assign t[3] = {cout_136_120[1], 120'b0};
    assign t[4] = {sout_136_120[2], 136'b0};
    assign t[5] = {cout_136_120[2], 136'b0};
    assign t[6] = {sout_136_120[3], 256'b0};
    assign t[7] = {cout_136_120[3], 256'b0};
    assign t[8] = {p16[31 : 0], 240'b0};

    // Output column adders.
    wire [27 : 0] output_cols[0 : NCOLS - 1];
    reg [27 : 0] output_cols_intermediate[0 : NCOLS - 1][0 : 1];

    genvar i;
    generate
        for (i = 0; i < NCOLS; i = i + 1) begin : columns
            always @(posedge clk) begin
                output_cols_intermediate[i][0] <= (t[0][24 * i +: 24] | t[6][24 * i +: 24]) + t[2][24 * i +: 24] + t[8][24 * i +: 24];
                output_cols_intermediate[i][1] <= t[4][24 * i +: 24] + (t[1][24 * i +: 24] | t[7][24 * i +: 24]) + (t[3][24 * i +: 24] | t[5][24 * i +: 24]);
            end
            
            assign output_cols[i] = output_cols_intermediate[i][0] + output_cols_intermediate[i][1];
        end
    endgenerate

    // Sum and carry outputs. 
    assign cout[0 +: 4] = 4'b0;
    generate
        for (i = 0; i < NCOLS - 1; i = i + 1) begin : outputs
            assign sout[24 * i +: 24] = output_cols[i][0 +: 24];
            assign cout[24 * i + 4 +: 20] = 20'b0;
            assign cout[24 * (i + 1) +: 4] = output_cols[i][24 +: 4];
        end
    endgenerate
    assign sout[PW - 1 : 24 * (NCOLS - 1)] = output_cols[NCOLS - 1][0 +: PW - 24 * (NCOLS - 1)];
    assign cout[PW - 1 : 24 * (NCOLS - 1) + 4] = {{(PW - 24 * (NCOLS - 1) - 4){1'b0}}};

    // Done.
    // The 16-bit multiplier finishes long before.
    always @(posedge clk)
        done <= &done_136_120;
endmodule
