# Run from repository root. Review UVM summaries; not an automatic pass detector.
foreach TEST {smoke_test random_test burst_test threshold_test simultaneous_test reset_test overflow_underflow_test clock_ratio_test} {
    transcript file results/${TEST}.log
    do sim/run.do
}
transcript file results/regression.log
