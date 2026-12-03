# Functional coverage plan

| Group | Coverpoint | Purpose |
|---|---|---|
| cg_write_flags | cp_wfull | Full low/high and rising/falling transitions |
| cg_write_flags | cp_waf | Almost-full low/high and transitions |
| cg_write_flags | cp_ovf | Overflow flag low/high |
| cg_write_flags | cx | Full versus almost-full combinations |
| cg_read_flags | cp_rempty | Empty low/high and transitions |
| cg_read_flags | cp_raef | Almost-empty low/high and transitions |
| cg_read_flags | cp_udf | Underflow flag low/high |
| cg_read_flags | cx | Empty versus almost-empty combinations |

Coverage samples on monitored requests, not every clock. Final flag transitions and newly asserted error flags may be missed. Crosses include potentially unreachable combinations; review before closure. Clock ratio is calculated but not covered. Proposed additional groups: occupancy, clock ratio, reset, data patterns, concurrent activity. No measured coverage is claimed.
