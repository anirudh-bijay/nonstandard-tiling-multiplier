`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: IIT Kanpur
// Engineer: Anirudh Cheriyachanaseri Bijay
// 
// Create Date: 31.10.2026 01:20:21
// Design Name: 
// Module Name: tb_standard_multiplier_120_136
// Project Name: slh-dsa
// Target Devices: 
// Tool Versions: Vivado 2025.2.1
// Description: 
// 
// Dependencies: 
//   standard_multiplier_120_136
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_standard_multiplier_120_136();
    reg clk, rst;
    initial begin
        clk = 1;
        forever #5 clk = ~clk;
    end
    initial begin
        rst = 1;
        #195 rst = 0;
    end
    
    wire [119 : 0] test_a = 120'hefcf1c0d9565c1b40b26961c7a4d7c;
    wire [135 : 0] test_b = 136'h69d96eb5c52c96cfd4045049ef72cbb321;
    
    reg [119 : 0] a;
    reg [135 : 0] b;
    reg reset;
    wire [255 : 0] sout, cout;
    wire done;
    
    standard_multiplier_120_136 dut(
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
            a <= 120'bx;
            b <= 136'bx;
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
