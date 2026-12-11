###################################################################

# Created by write_sdc on Thu Dec 10 03:42:53 2026

###################################################################
set sdc_version 2.2

set_units -time ns -resistance MOhm -capacitance fF -voltage V -current mA
create_clock -name virt_clk  -period 5  -waveform {0 2.5}
set_input_delay -clock virt_clk  0.5  [get_ports a]
set_input_delay -clock virt_clk  0.5  [get_ports b]
set_input_delay -clock virt_clk  0.5  [get_ports c]
set_output_delay -clock virt_clk  0.5  [get_ports sum]
set_output_delay -clock virt_clk  0.5  [get_ports carry]
