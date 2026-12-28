# FPGA implementation of 256-bit multiplier using non-standard DSP tiling

DSP blocks on FPGAs can function as asymmetric multipliers for integer operands of small
bit widths (<30). Larger multipliers of arbitrary dimensions can then be constructed by
decomposing operands into widths suitable as operands to the DSP multipliers, with
the resulting partial products then summed up in fabric after appropriate shifting
to factor in place value. The problem of ascertaining the optimal operand decomposition
for multipliers of given operand widths to minimise the number of DSP multiplications
is equivalent to the problem of generating an optimal tiling of a rectangle of dimensions
those of the multiplier using tiles of dimensions those of the DSP multiplier.

The standard tiling approach is to lay all tiles in the same orientation and form a
rectangular grid of such tiles to cover the entire rectangle. The paper
[*Tile Before Multiplication: An Efficient Strategy to Optimize DSP Multiplier for Accelerating Prime Field ECC for NIST Curves*](https://doi.org/10.1145/2593069.2593234)
gives a generic technique to achieve tiling that is optimal for rectangles whose
sides are a linear combination of the tile dimensions.

The [DSP48E1](https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/DSP48E1)
found in AMD 7 Series FPGAs can function as a 24 bit × 17 bit unsigned
integer multiplier. Since $256 = 24 \times 5 + 17 \times 8$ is a linear combination of
$24$ and $17$, the tiling generated for a symmetric 256-bit unsigned integer multiplier
by the above technique is optimal. The tiling uses four 120 bit × 136 bit multipliers
and a 16 bit × 16 bit multiplier. As $120 = 24 \times 5$ and $136 = 17 \times 8$,
standard tiling is already optimal for 120 bit × 136 bit multipliers.

Here, we design, implement and verify a symmetric 256-bit unsigned integer multiplier
on a 7 Series FPGA using the above strategy. To limit DSP block consumption, we
split the computation over multiple cycles, using only 5 DSP blocks per 120 bit × 136
bit multiplier in place of the 40 required for a single-cycle result. The multiplier
also produces its output in a redundant number format to avoid a 512-bit carry
chain at the end.

This project is undertaken in partial fulfilment of the requirements of the course
[CS612: Computer Arithmetic on FPGA](https://www.cse.iitk.ac.in/pages/CS612.html) offered at
[IIT Kanpur](https://iitk.ac.in) in Fall 2026 instructed by
[Prof. Debapriya Basu Roy](https://www.cse.iitk.ac.in/users/dbroy).

## Building the Project

You will need the [AMD Vivado™ Design Suite](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html)
to build the project.

To build, simply add all files under the [`src`](src) and [`ip`](ip)
directories into a new Vivado project as design sources, the test benches under
[`test`](test) as simulation sources, and the XDC files under
[`constraints`](constraints) as constraints. Alternatively, you may run the Tcl
script [`build.tcl`](build.tcl) in the Vivado Tcl Shell opened in the repo root.

> [!NOTE]
> If, on adding the files, the IPs show up as 'locked', right-click on each
  locked IP in the *Sources* tab and select 'Upgrade IP'.

## Results

The design implemented standalone on a PYNQ-Z2 FPGA development board achieves
a clock frequency of 257 MHz with a latency of 13 clock cycles. The
implemented design had an LUT count of 3712 and utilised 21 DSP slices.

The design was verified on the board by interfacing it with
the [Zynq™ 7000 Processing System](https://www.amd.com/en/products/adaptive-socs-and-fpgas/intellectual-property/processing_system7.html).