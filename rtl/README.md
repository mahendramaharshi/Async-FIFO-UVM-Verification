# Async FIFO RTL

New reference implementation matching the supplied UVM top-level DUT interface. Compile `async_fifo_pkg.sv` before `async_fifo.sv`. Default configuration: 32-bit data, depth 16, two synchronization stages, almost-full 14, almost-empty 2, registered read output.

- Power-of-two depth >= 2; Gray pointer CDC with extra wrap bit.
- Generic synchronizers only; library mode is unsupported.
- FWFT option uses asynchronous memory read; target RAM inference may differ.
- Sticky errors use set-over-clear priority.
- Reset contract: stop traffic, assert both resets to flush the FIFO, release each reset safely in its own clock domain, then resume traffic after synchronization. Unilateral mid-traffic reset is not supported. The existing UVM reset test must be adapted to this contract.
- Physical implementation needs CDC review, Gray-bus skew/max-delay constraints and reset recovery/removal checks. ASYNC_REG attributes alone are not sufficient.
- Newly authored RTL, not recovered original RTL. No simulator or synthesis validation performed.
