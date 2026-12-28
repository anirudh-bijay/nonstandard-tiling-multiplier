`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: IIT Kanpur
// Engineer: Anirudh Cheriyachanaseri Bijay
// 
// Create Date: 31.10.2026 01:20:21
// Design Name: 
// Module Name: tb_nonstandard_multiplier_256_256
// Project Name: slh-dsa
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


module tb_nonstandard_multiplier_256_256();
    reg clk, rst;
    initial begin
        clk = 1;
        forever #5 clk = ~clk;
    end
    initial begin
        rst = 1;
        #195 rst = 0;
    end
    
    wire [255 : 0] test_a = 256'h44e3bffcb9f5a550480a84fff279d1d9a33e7bfb9ce4d61a40274778714d76ed;
    wire [255 : 0] test_b = 256'h685ed430c3827b5eaf700bffb7275952adb95e95a46311ccaa089a082dd6d847;
    
    reg [255 : 0] a;
    reg [255 : 0] b;
    reg reset;
    wire [511 : 0] sout, cout;
    wire done;
    
    nonstandard_multiplier_256_256 dut(
        .a(a),
        .b(b),
        .clk(clk),
        .rst(reset),
        .sout(sout),
        .cout(cout),
        .done(done)
    );
    
    integer cycles;
    always @(posedge clk)
        if (rst) begin
            cycles <= -1;
            a <= 256'bx;
            b <= 256'bx;
            reset <= 0;
        end else if (cycles == -1) begin
            cycles <= cycles + 1;
            a <= test_a;
            b <= test_b;
            reset <= 1;
        end else if (reset) begin
            cycles <= cycles + 1;
            reset <= 0;
        end else
            cycles <= cycles + 1;
    
    always @(posedge clk)
        if (done)
            if (test_a * test_b == sout + cout)
                $display("Testcase passed in %d cycles.", cycles);
            else
                $display("Testcase failed.");
endmodule
