`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: IIT Kanpur
// Engineer: Anirudh Cheriyachanaseri Bijay
// 
// Create Date: 31.10.2026 03:22:01
// Design Name: 
// Module Name: impl_wrapper_nonstandard_multiplier_256_256
// Project Name: nonstandard-tiling-multiplier
// Target Devices: 
// Tool Versions: Vivado 2025.2.1
// Description: 
// 
// Dependencies: 
//   nonstandard_multiplier_256_256
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module impl_wrapper_nonstandard_multiplier_256_256 #(
    localparam AW = 256,
    localparam BW = 256,
    localparam PW = AW + BW
)(
    input a_in,
    input a_ce,
    input b_in,
    input b_ce,
    input clk,
    input rst,
    output sout,
    output cout,
    output reg done
);
    reg [AW - 1 : 0] a;
    reg [BW - 1 : 0] b;
    always @(posedge clk) begin
        if (a_ce)
            a <= {a, a_in};
        if (b_ce)
            b <= {b, b_in};
    end
    
    wire [PW - 1 : 0] cout_wire, sout_wire;
    wire done_wire;
    nonstandard_multiplier_256_256 dut(
        .a(a),
        .b(b),
        .clk(clk),
        .rst(rst),
        .sout(sout_wire),
        .cout(cout_wire),
        .done(done_wire)
    );
    
    reg [PW - 1 : 0] cout_reg, sout_reg;
    always @(posedge clk) begin
        if (done_wire) begin
            cout_reg <= cout_wire;
            sout_reg <= sout_wire;
        end else begin
            cout_reg <= {cout_reg, 1'b0};
            sout_reg <= {sout_reg, 1'b0};
        end
        done <= done_wire;
    end

    assign cout = cout_reg[PW - 1];
    assign sout = sout_reg[PW - 1];
endmodule
