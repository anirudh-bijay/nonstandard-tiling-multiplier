`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: IIT Kanpur
// Engineer: Anirudh Cheriyachanaseri Bijay
// 
// Create Date: 27.10.2026 16:50:36
// Design Name: 
// Module Name: standard_multiplier_136_120
// Project Name: nonstandard-tiling-multiplier
// Target Devices: 
// Tool Versions: Vivado 2025.2.1
// Description: 
// 
// Dependencies: 
//   dsp_multiplier_24_17
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module standard_multiplier_120_136 #(
    localparam AW = 120,
    localparam BW = 136,
    localparam PW = AW + BW,
    localparam NCOLS = (AW + BW) / 24 + ((AW + BW) % 24 != 0)
)(
    input [AW - 1 : 0] a,
    input [BW - 1 : 0] b,
    input clk,
    input rst,
    output [PW - 1 : 0] sout,
    output [PW - 1 : 0] cout,
    output reg done
);
    // Shift register for b.
    reg [BW - 1 : 0] b_shreg;
    always @(posedge clk)
        if (rst)
            b_shreg <= b;
        else
            b_shreg <= {17'b0, b_shreg[BW - 1 : 17]};
            
    // Partial product registers (DSP outputs).
    wire [47 : 0] m[0 : AW / 24 - 1];

    // DSP blocks.
    wire dspsel;
    genvar i;
    generate
        for (i = 0; i < AW / 24; i = i + 1) begin : dsp
            dsp_multiplier_24_17 dsp(
              .CLK(clk),                                            // input wire CLK
              .SCLRP(rst),                                          // input wire SCLRP
              .SEL(dspsel),                                         // input wire [0 : 0] SEL
              .A({1'b0, a[24 * i +: 24]}),                          // input wire [24 : 0] A
              .B({1'b0, rst ? b[0 +: 17] : b_shreg[17 +: 17]}),     // input wire [17 : 0] B
              .P(m[i])                                              // output wire [47 : 0] P
            );
        end
    endgenerate
    
    // Rescheduler.
    reg [23 : 0] output_cols_in[0 : NCOLS - 1];
    wire [3 : 0] sel[0 : NCOLS - 1];

    /*  output_cols_in[10]                      output_cols_in[9]                       output_cols_in[8]                       output_cols_in[7]                       output_cols_in[6]                       output_cols_in[5]                       output_cols_in[4]                       output_cols_in[3]                       output_cols_in[2]                       output_cols_in[1]                       output_cols_in[0]
     * --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
     *    0                                       0                                       0                                       0                                       0                                       0                                       {7'b0, m[4][16:0]}                      {7'b0, m[3][16:0]}                      {7'b0, m[2][16:0]}                      {7'b0, m[1][16:0]}                      {7'b0, m[0][16:0]}
     *  + 0                                     + 0                                     + 0                                     + 0                                     + 0                                     + {14'b0, m[4][16:7]}                   + {m[4][6:0], 7'b0, m[3][16:7]}         + {m[3][6:0], 7'b0, m[2][16:7]}         + {m[2][6:0], 7'b0, m[1][16:7]}         + {m[1][6:0], 7'b0, m[0][16:7]}         + {m[0][6:0], 17'b0}
     *  + 0                                     + 0                                     + 0                                     + 0                                     + {21'b0, m[4][16:14]}                  + {m[4][13:0], 7'b0, m[3][16:14]}       + {m[3][13:0], 7'b0, m[2][16:14]}       + {m[2][13:0], 7'b0, m[1][16:14]}       + {m[1][13:0], 7'b0, m[0][16:14]}       + {m[0][13:0], 10'b0}
     *  + 0                                     + 0                                     + 0                                     + 0                                     + {4'b0, m[4][16:0], 3'b0}              + {4'b0, m[3][16:0], 3'b0}              + {4'b0, m[2][16:0], 3'b0}              + {4'b0, m[1][16:0], 3'b0}              + {4'b0, m[0][16:0], 3'b0}
     *  + 0                                     + 0                                     + 0                                     + {11'b0, m[4][16:4]}                   + {m[4][3:0], 7'b0, m[3][16:4]}         + {m[3][3:0], 7'b0, m[2][16:4]}         + {m[2][3:0], 7'b0, m[1][16:4]}         + {m[1][3:0], 7'b0, m[0][16:4]}         + {m[0][3:0], 20'b0}
     *  + 0                                     + 0                                     + {18'b0, m[4][16:11]}                  + {m[4][10:0], 7'b0, m[3][16:11]}       + {m[3][10:0], 7'b0, m[2][16:11]}       + {m[2][10:0], 7'b0, m[1][16:11]}       + {m[1][10:0], 7'b0, m[0][16:11]}       + {m[0][10:0], 13'b0}
     *  + 0                                     + 0                                     + {1'b0, m[4][16:0], 6'b0}              + {1'b0, m[3][16:0], 6'b0}              + {1'b0, m[2][16:0], 6'b0}              + {1'b0, m[1][16:0], 6'b0}              + {1'b0, m[0][16:0], 6'b0}
     *  + 0                                     + {8'b0, m[4][16:1]}                    + {m[4][0:0], 7'b0, m[3][16:1]}         + {m[3][0:0], 7'b0, m[2][16:1]}         + {m[2][0:0], 7'b0, m[1][16:1]}         + {m[1][0:0], 7'b0, m[0][16:1]}         + {m[0][0:0], 23'b0}
     *  + {8'b0, m[4][40:25]}                   + {m[4][24:17], m[3][40:25]}            + {m[3][24:17], m[2][40:25]}            + {m[2][24:17], m[1][40:25]}            + {m[1][24:17], m[0][40:25]}            + {m[0][24:17], 16'b0}
     */
    always @(posedge clk) begin
        // output_cols_in[0]
        case (sel[0])
            4'b0000: output_cols_in[0] <= {7'b0, m[0][16 : 0]};
            4'b0001: output_cols_in[0] <= {m[0][6 : 0], 17'b0};
            default: output_cols_in[0] <= 24'b0;
        endcase

        // output_cols_in[1]
        case (sel[1])
            4'b0000: output_cols_in[1] <= {7'b0, m[1][16 : 0]};
            4'b0001: output_cols_in[1] <= {m[1][6 : 0], 7'b0, m[0][16 : 7]};
            4'b0010: output_cols_in[1] <= {m[0][13 : 0], 10'b0};
            default: output_cols_in[1] <= 24'b0;
        endcase

        // output_cols_in[2]
        case (sel[2])
            4'b0000: output_cols_in[2] <= {7'b0, m[2][16 : 0]};
            4'b0001: output_cols_in[2] <= {m[2][6 : 0], 7'b0, m[1][16 : 7]};
            4'b0010: output_cols_in[2] <= {m[1][13 : 0], 7'b0, m[0][16 : 14]};
            4'b0011: output_cols_in[2] <= {4'b0, m[0][16 : 0], 3'b0};
            4'b0100: output_cols_in[2] <= {m[0][3 : 0], 20'b0};
            default: output_cols_in[2] <= 24'b0;
        endcase

        // output_cols_in[3]
        case (sel[3])
            4'b0000: output_cols_in[3] <= {7'b0, m[3][16 : 0]};
            4'b0001: output_cols_in[3] <= {m[3][6 : 0], 7'b0, m[2][16 : 7]};
            4'b0010: output_cols_in[3] <= {m[2][13 : 0], 7'b0, m[1][16 : 14]};
            4'b0011: output_cols_in[3] <= {4'b0, m[1][16 : 0], 3'b0};
            4'b0100: output_cols_in[3] <= {m[1][3 : 0], 7'b0, m[0][16 : 4]};
            4'b0101: output_cols_in[3] <= {m[0][10 : 0], 13'b0};
            default: output_cols_in[3] <= 24'b0;
        endcase

        // output_cols_in[4]
        case (sel[4])
            4'b0000: output_cols_in[4] <= {7'b0, m[4][16 : 0]};
            4'b0001: output_cols_in[4] <= {m[4][6 : 0], 7'b0, m[3][16 : 7]};
            4'b0010: output_cols_in[4] <= {m[3][13 : 0], 7'b0, m[2][16 : 14]};
            4'b0011: output_cols_in[4] <= {4'b0, m[2][16 : 0], 3'b0};
            4'b0100: output_cols_in[4] <= {m[2][3 : 0], 7'b0, m[1][16 : 4]};
            4'b0101: output_cols_in[4] <= {m[1][10 : 0], 7'b0, m[0][16 : 11]};
            4'b0110: output_cols_in[4] <= {1'b0, m[0][16 : 0], 6'b0};
            4'b0111: output_cols_in[4] <= {m[0][0 : 0], 23'b0};
            default: output_cols_in[4] <= 24'b0;
        endcase

        // output_cols_in[5]
        case (sel[5])
            4'b0001: output_cols_in[5] <= {14'b0, m[4][16 : 7]};
            4'b0010: output_cols_in[5] <= {m[4][13 : 0], 7'b0, m[3][16 : 14]};
            4'b0011: output_cols_in[5] <= {4'b0, m[3][16 : 0], 3'b0};
            4'b0100: output_cols_in[5] <= {m[3][3 : 0], 7'b0, m[2][16 : 4]};
            4'b0101: output_cols_in[5] <= {m[2][10 : 0], 7'b0, m[1][16 : 11]};
            4'b0110: output_cols_in[5] <= {1'b0, m[1][16 : 0], 6'b0};
            4'b0111: output_cols_in[5] <= {m[1][0 : 0], 7'b0, m[0][16 : 1]};
            4'b1000: output_cols_in[5] <= {m[0][24 : 17], 16'b0};
            default: output_cols_in[5] <= 24'b0;
        endcase

        // output_cols_in[6]
        case (sel[6])
            4'b0010: output_cols_in[6] <= {21'b0, m[4][16 : 14]};
            4'b0011: output_cols_in[6] <= {4'b0, m[4][16 : 0], 3'b0};
            4'b0100: output_cols_in[6] <= {m[4][3 : 0], 7'b0, m[3][16 : 4]};
            4'b0101: output_cols_in[6] <= {m[3][10 : 0], 7'b0, m[2][16 : 11]};
            4'b0110: output_cols_in[6] <= {1'b0, m[2][16 : 0], 6'b0};
            4'b0111: output_cols_in[6] <= {m[2][0 : 0], 7'b0, m[1][16 : 1]};
            4'b1000: output_cols_in[6] <= {m[1][24 : 17], m[0][40 : 25]};
            default: output_cols_in[6] <= 24'b0;
        endcase

        // output_cols_in[7]
        case (sel[7])
            4'b0100: output_cols_in[7] <= {11'b0, m[4][16 : 4]};
            4'b0101: output_cols_in[7] <= {m[4][10 : 0], 7'b0, m[3][16 : 11]};
            4'b0110: output_cols_in[7] <= {1'b0, m[3][16 : 0], 6'b0};
            4'b0111: output_cols_in[7] <= {m[3][0 : 0], 7'b0, m[2][16 : 1]};
            4'b1000: output_cols_in[7] <= {m[2][24 : 17], m[1][40 : 25]};
            default: output_cols_in[7] <= 24'b0;
        endcase

        // output_cols_in[8]
        case (sel[8])
            4'b0101: output_cols_in[8] <= {18'b0, m[4][16 : 11]};
            4'b0110: output_cols_in[8] <= {1'b0, m[4][16 : 0], 6'b0};
            4'b0111: output_cols_in[8] <= {m[4][0 : 0], 7'b0, m[3][16 : 1]};
            4'b1000: output_cols_in[8] <= {m[3][24 : 17], m[2][40 : 25]};
            default: output_cols_in[8] <= 24'b0;
        endcase

        // output_cols_in[9]
        case (sel[9])
            4'b0111: output_cols_in[9] <= {8'b0, m[4][16 : 1]};
            4'b1000: output_cols_in[9] <= {m[4][24 : 17], m[3][40 : 25]};
            default: output_cols_in[9] <= 24'b0;
        endcase

        // output_cols_in[10]
        case (sel[10])
            4'b1000: output_cols_in[10] <= {8'b0, m[4][40 : 25]};
            default: output_cols_in[10] <= 24'b0;
        endcase
    end

    // Control logic.
    reg [3 : 0] state;
    always @(posedge clk)
        if (rst)
            state <= 4'b1111;
        else if (state == 4'b1010)
            state <= 4'b1010;
        else
            state <= state + 1'b1;

    assign dspsel = !rst && state >= 4'b0110 && state != 4'b1111;
    generate
        for (i = 0; i < NCOLS; i = i + 1) begin : selgen
            assign sel[i] = state;
        end
    endgenerate
    
    // Output column accumulators.
    reg [27 : 0] output_cols[0 : NCOLS - 1];
    reg output_cols_rst;

    always @(posedge clk)
        output_cols_rst <= rst;

    generate
        for (i = 0; i < NCOLS; i = i + 1) begin : accumulators
            always @(posedge clk)
                if (output_cols_rst)
                    output_cols[i] <= 27'b0;
                else
                    output_cols[i] <= output_cols[i] + output_cols_in[i];
        end
    endgenerate

    // Sum and carry outputs.
    assign cout[0 +: 3] = 3'b0;
    generate
        for (i = 0; i < NCOLS - 1; i = i + 1) begin : outputs
            assign sout[24 * i +: 24] = output_cols[i][0 +: 24];
            assign cout[24 * i + 3 +: 21] = 21'b0;
            assign cout[24 * (i + 1) +: 3] = output_cols[i][24 +: 3];
        end
    endgenerate
    assign sout[PW - 1 : 24 * (NCOLS - 1)] = output_cols[NCOLS - 1][0 +: PW - 24 * (NCOLS - 1)];
    assign cout[PW - 1 : 24 * (NCOLS - 1) + 3] = {{(PW - 24 * (NCOLS - 1) - 3){1'b0}}};

    // Done.
    always @(posedge clk)
        done <= state == 4'b1001;
endmodule
