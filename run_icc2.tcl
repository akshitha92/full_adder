# ==============================================================================
# ICC2 Place & Route Script with Power Rings & Rails (FUll Adder - NanGate 45nm)
# ==============================================================================
set PDK_DIR    "/home/stic25/Synopsys/PDKs/NanGate45-Synopsys-Enablement/NanGate45"
set PROJ_DIR   "/home/stic25/Synopsys/projects/akshitha"
set REF_LIB    "/home/stic25/Synopsys/PDKs/nangate45.ndm"
set DESIGN_LIB "$PROJ_DIR/3_physical_design/full_adder_lib"
set OUT_DIR    "$PROJ_DIR/3_physical_design/pnr_report"
set TECH_FILE  "$PDK_DIR/tf/NangateOpenCellLibrary.tf"

file mkdir "$PROJ_DIR/3_physical_design"
file mkdir $OUT_DIR

# 1. Create Design Library & Import Synthesized Netlist
file delete -force $DESIGN_LIB
create_lib -technology $TECH_FILE -ref_libs [list $REF_LIB] $DESIGN_LIB

read_verilog "$PROJ_DIR/2_synthesis/fulladder_report/netlist.v"
current_design full_adder
link_block

read_sdc "$PROJ_DIR/2_synthesis/fulladder_report/constraints.sdc"

# 2. Load Real NanGate45 TLUPlus Parasitics & Layer Map
set TLUPLUS_MAX "$PDK_DIR/tlup/NangateOpenCellLibrary.tlup"
set TLUPLUS_MAP "$PDK_DIR/tlup/NangateOpenCellLibrary.layermap"
read_parasitic_tech -tlup $TLUPLUS_MAX -layermap $TLUPLUS_MAP -name max_tlup
set_parasitic_parameters -early_spec max_tlup -late_spec max_tlup

# Set preferred routing directions for NanGate45 metal stack
catch {set_attribute [get_layers {metal1 metal3 metal5 metal7 metal9}] routing_direction horizontal}
catch {set_attribute [get_layers {metal2 metal4 metal6 metal8 metal10}] routing_direction vertical}

# 3. Floorplan & Logical Power/Ground Net Connections
initialize_floorplan -core_utilization 0.6 -core_offset {5 5 5 5}

create_net -power  VDD
create_net -ground VSS
connect_pg_net -net VDD [get_pins -hierarchical "*/VDD"]
connect_pg_net -net VSS [get_pins -hierarchical "*/VSS"]

# 4. Physical Power Network Synthesis (VDD/VSS Core Rings + M1 Std-Cell Rails)
# 4a. Define concentric VDD/VSS ring around the core boundary (M5 horiz, M6 vert)
create_pg_ring_pattern core_ring_pat \
    -horizontal_layer metal5 -horizontal_width 0.4 -horizontal_spacing 0.4 \
    -vertical_layer   metal6 -vertical_width   0.4 -vertical_spacing   0.4 \
    -corner_bridge true

set_pg_strategy core_ring_strat \
    -core \
    -pattern {{name: core_ring_pat} {nets: {VDD VSS}} {offset: {1.0 1.0}}} \
    -extension {{stop: design_boundary_and_generate_pin}}

compile_pg -strategies core_ring_strat

# 4b. Create standard-cell M1 power/ground follow-pin rails & staple vias to rings
create_pg_std_cell_conn_pattern std_rail_pat -layers {metal1}

set_pg_strategy std_rail_strat \
    -core \
    -pattern {{name: std_rail_pat} {nets: {VDD VSS}}}

compile_pg -strategies std_rail_strat

# Re-bind logical PG connections after physical rail generation
connect_pg_net -automatic

# 5. Pin Placement, Cell Placement & Detail Routing
place_pins -self
place_opt
route_auto

# 6. Save Routed Design & Export Signoff Files, Reports & DRC/LVS Checks
save_block -as full_adder_routed

write_verilog "$OUT_DIR/full_adder_routed.v"
write_sdf     "$OUT_DIR/full_adder_routed.sdf"
write_gds     "$OUT_DIR/full_adder.gds"

report_qor    > "$OUT_DIR/qor.rpt"
report_timing > "$OUT_DIR/timing.rpt"
report_power  > "$OUT_DIR/power.rpt"
check_routes  -open_net true > "$OUT_DIR/drc.rpt"
check_lvs     > "$OUT_DIR/lvs.rpt"

puts "--- ICC2 PLACE & ROUTE WITH POWER RINGS & RAILS COMPLETED ---"
exit


