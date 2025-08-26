https://docs.amd.com/r/en-US/ug937-vivado-design-suite-simulation-tutorial/Code-Coverage-Functionality-Supported-by-xelab/xsim

Antes de Simulación -----------------
DB: database
sim_1: Simulation set

set_property -name {xsim.elaborate.coverage.name} -value {DB1} -objects [get_filesets sim_1]
set_property -name {xsim.elaborate.coverage.dir} -value {cRun1} -objects [get_filesets sim_1] 
set_property -name {xsim.elaborate.coverage.type} -value {sbct} -objects [get_filesets sim_1]
Después de Simulación ------------------
write_xsim_coverage -cov_db_dir cRun1 -cov_db_name DB1
export_xsim_coverage -cov_db_name DB1 -cov_db_dir cRun1 -output_dir cReport1 -open_html true 
