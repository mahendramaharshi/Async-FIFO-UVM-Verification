`timescale 1ns/1ps
interface async_fifo_if #(
  parameter int DATA_WIDTH  = 32,
  parameter int FIFO_DEPTH  = 16,
  parameter int SYNC_STAGES = 2
)(
  input logic wclk,
  input logic rclk
);
  localparam int ADDR_WIDTH = $clog2(FIFO_DEPTH);
  logic                  wrst_n;
  logic                  wr_en;
  logic [DATA_WIDTH-1:0] wr_data;
  logic                  wfull;
  logic                  walmost_full;
  logic [ADDR_WIDTH:0]   wfill_count;
  logic                  overflow_error;
  logic                  clr_overflow;
  logic                  rrst_n;
  logic                  rd_en;
  logic [DATA_WIDTH-1:0] rd_data;
  logic                  rempty;
  logic                  ralmost_empty;
  logic [ADDR_WIDTH:0]   rfill_count;
  logic                  underflow_error;
  logic                  clr_underflow;
  // Write driver clocking block
  clocking wr_drv_cb @(posedge wclk);
    default input #1step output #1;
    output wrst_n, wr_en, wr_data, clr_overflow;
    input  wfull, walmost_full, wfill_count, overflow_error;
  endclocking
  // Write monitor clocking block
  clocking wr_mon_cb @(posedge wclk);
    default input #1step;
    input wrst_n, wr_en, wr_data, wfull, walmost_full;
    input wfill_count, overflow_error, clr_overflow;
  endclocking
  // Read driver clocking block
  clocking rd_drv_cb @(posedge rclk);
    default input #1step output #1;
    output rrst_n, rd_en, clr_underflow;
    input  rempty, ralmost_empty, rd_data, rfill_count, underflow_error;
  endclocking
  // Read monitor clocking block
  clocking rd_mon_cb @(posedge rclk);
    default input #1step;
    input rrst_n, rd_en, rempty, ralmost_empty;
    input rd_data, rfill_count, underflow_error, clr_underflow;
  endclocking
  // Interface assertions
  property p_no_wr_full;
    @(posedge wclk) disable iff (!wrst_n)
    (wfull && wr_en) |=> $stable(wfill_count);
  endproperty
  assert property (p_no_wr_full)
    else $warning("[IF-A2] wr_en while wfull!");
  property p_no_rd_empty;
    @(posedge rclk) disable iff (!rrst_n)
    (rempty && rd_en) |=> $stable(rfill_count);
  endproperty
  assert property (p_no_rd_empty)
    else $warning("[IF-A3] rd_en while rempty!");
  property p_overflow;
    @(posedge wclk) disable iff (!wrst_n)
    (wr_en && wfull) |=> overflow_error;
  endproperty
  assert property (p_overflow)
    else $error("[IF-A7] overflow_error not set!");
  property p_underflow;
    @(posedge rclk) disable iff (!rrst_n)
    (rd_en && rempty) |=> underflow_error;
  endproperty
  assert property (p_underflow)
    else $error("[IF-A8] underflow_error not set!");
endinterface : async_fifo_if
