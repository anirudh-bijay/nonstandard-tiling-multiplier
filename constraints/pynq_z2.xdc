# Clock signal 200 MHz

create_clock -add -name clk -period 3.884 -waveform {0 1.942} [get_ports { clk }];