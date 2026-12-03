# Async FIFO UVM Verification
SystemVerilog / UVM 1.2 verification of a 32-bit, 16-entry asynchronous FIFO with Gray-code CDC. Two agents, eight tests, queue scoreboard, two covergroups and four interface assertions.

## Repository
- rtl: placeholders for original DUT sources
- tb: separated supplied UVM testbench
- docs: specification, plans and architecture
- sim: file list and example Questa scripts
- results: unexecuted result templates

## Run
Insert original RTL and dependencies, adjust sim/files.f, configure UVM 1.2 and simulator DPI library, then from the repository root use `vsim -c -do "set TEST smoke_test; do sim/run.do; quit -f"`. The example scripts target Questa, not the original Riviera/Xcelium setup, and are untested. For those simulators use the same compile order with their UVM setup.

## Status
Source split only; no simulation performed. Interface moved before package, test wrappers moved into package, and run_test ordered after config_db setup. Original functional behavior retained. See verification and coverage plans for known gaps. RTL and real results are not supplied. Do not claim regression pass or coverage closure.
