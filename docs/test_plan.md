# Test plan

| Test | Stimulus | Purpose |
|---|---|---|
| smoke_test | 8 writes and 8 reads | Basic ordering |
| random_test | 100 randomized writes and reads each | Random data and idle gaps |
| burst_test | 20 writes and reads each | Sustained traffic with backpressure |
| threshold_test | Fill 16 then drain 16 | Almost-full at 14, almost-empty at 2 |
| simultaneous_test | 58 writes and reads each | Concurrent traffic |
| reset_test | 12 writes, 8 reads and independent resets | Recovery; reset policy unresolved |
| overflow_underflow_test | 20 write/read requests each | Intended 4 rejected writes and reads; force flags missing |
| clock_ratio_test | 200 randomized writes and reads each | CDC stress; change top periods per run |

Clock period pairs (write/read ns): 10/10, 5/10, 5/20, 2/20, 10/5, 20/5, 20/2. Edit tb_top before each run. Frequency ratio is read period divided by write period.
