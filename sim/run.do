# Questa/ModelSim with UVM 1.2 configured; launch from repository root.
if {![info exists ::env(UVM_HOME)]} {error "Set UVM_HOME to UVM 1.2 installation"}
if {![info exists TEST]} {set TEST smoke_test}
if {![file exists work]} {vlib work}
vlog -sv +incdir+$::env(UVM_HOME)/src $::env(UVM_HOME)/src/uvm_pkg.sv -f sim/files.f
vsim -c -sv_lib $::env(UVM_HOME)/lib/uvm_dpi tb_top +UVM_TESTNAME=$TEST
run -all
quit -sim
