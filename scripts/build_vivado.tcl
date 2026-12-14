# ============================================================================
# Vivado 2022.1 Automated Project Creation, Synthesis, Impl & Bitstream Script
# Target: ZedBoard (xc7z020clg484-1) - Single-Cycle ARM Processor (VHDL)
# ============================================================================
set proj_name "arm_single_cycle_zedboard"
set proj_dir  "D:/thuchanhthietkeso/projectcuoiky/vivado_proj"
set part_name "xc7z020clg484-1"

create_project $proj_name $proj_dir -part $part_name -force

# Add RTL VHDL sources
add_files -norecurse [glob D:/thuchanhthietkeso/projectcuoiky/rtl/*.vhd]

# Add memfile.dat for both synthesis and simulation
add_files -norecurse D:/thuchanhthietkeso/projectcuoiky/sim/memfile.dat

# Add ZedBoard constraints
add_files -fileset constrs_1 -norecurse D:/thuchanhthietkeso/projectcuoiky/constraints/zedboard_arm.xdc

# Add Testbench to simulation fileset
add_files -fileset sim_1 -norecurse D:/thuchanhthietkeso/projectcuoiky/sim/tb_top.vhd
add_files -fileset sim_1 -norecurse D:/thuchanhthietkeso/projectcuoiky/sim/memfile.dat

# Set top modules
set_property top zedboard_top [current_fileset]
set_property top tb_top [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "=== Project created successfully at $proj_dir ==="
puts "=== Running Synthesis ==="
launch_runs synth_1 -jobs 8
wait_on_run synth_1

puts "=== Running Implementation & Bitstream Generation ==="
launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1

# Open implemented design and export reports
open_run impl_1
file mkdir D:/thuchanhthietkeso/projectcuoiky/reports
report_utilization -file D:/thuchanhthietkeso/projectcuoiky/reports/utilization_impl.rpt
report_timing_summary -file D:/thuchanhthietkeso/projectcuoiky/reports/timing_summary_impl.rpt

puts "=== DONE! Bitstream & Reports generated ==="
