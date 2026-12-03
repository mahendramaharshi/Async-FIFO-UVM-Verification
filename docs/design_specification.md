# Design specification
Derived from the supplied testbench interface; original RTL was not supplied.

| Parameter | Default |
|---|---:|
| DATA_WIDTH | 32 |
| FIFO_DEPTH | 16 |
| SYNC_STAGES | 2 |
| AF_THRESHOLD | 14 |
| AE_THRESHOLD | 2 |
| FWFT_MODE | 0 |

Independent write/read clocks and active-low resets. Write when wr_en && !wfull; read when rd_en && !rempty. Expected FIFO ordering, full/empty protection and almost-full/empty thresholds. Fill counts are domain-local estimates. Error flags are intended to be sticky with explicit clear inputs; clear priority and independent reset semantics require RTL specification confirmation.

| Domain | Inputs | Outputs |
|---|---|---|
| Write | wclk, wrst_n, wr_en, wr_data, clr_overflow | wfull, walmost_full, wfill_count, overflow_error |
| Read | rclk, rrst_n, rd_en, clr_underflow | rd_data, rempty, ralmost_empty, rfill_count, underflow_error |
