`timescale 1ns/1ps
`include "uvm_macros.svh"
module tb_top;

  import uvm_pkg::*;
  import async_fifo_tb_pkg::*;
  parameter int DATA_WIDTH   = 32;
  parameter int FIFO_DEPTH   = 16;
  parameter int SYNC_STAGES  = 2;
  parameter int AF_THRESHOLD = 14;
  parameter int AE_THRESHOLD = 2;

  // Clocks
  real wclk_period = 10.0;
  real rclk_period = 10.0;
  logic wclk, rclk;

  initial wclk = 1'b0;
  always  #(wclk_period/2.0) wclk = ~wclk;

  initial begin
    rclk = 1'b0;
    #(rclk_period * 0.37);
    rclk = 1'b0;
    forever #(rclk_period/2.0) rclk = ~rclk;
  end

  // Interface
  async_fifo_if #(
    .DATA_WIDTH (DATA_WIDTH),
    .FIFO_DEPTH (FIFO_DEPTH),
    .SYNC_STAGES(SYNC_STAGES)
  ) fifo_if (.wclk(wclk), .rclk(rclk));

  // DUT
  async_fifo #(
    .DATA_WIDTH      (DATA_WIDTH),
    .FIFO_DEPTH      (FIFO_DEPTH),
    .SYNC_STAGES     (SYNC_STAGES),
    .AF_THRESHOLD    (AF_THRESHOLD),
    .AE_THRESHOLD    (AE_THRESHOLD),
    .FWFT_MODE       (0),
    .USE_LIBRARY_SYNC(0),
    .SYNC_CELL_NAME  ("SDFFRS")
  ) dut (
    .wclk           (fifo_if.wclk),
    .wrst_n         (fifo_if.wrst_n),
    .wr_en          (fifo_if.wr_en),
    .wr_data        (fifo_if.wr_data),
    .wfull          (fifo_if.wfull),
    .walmost_full   (fifo_if.walmost_full),
    .wfill_count    (fifo_if.wfill_count),
    .overflow_error (fifo_if.overflow_error),
    .rclk           (fifo_if.rclk),
    .rrst_n         (fifo_if.rrst_n),
    .rd_en          (fifo_if.rd_en),
    .rd_data        (fifo_if.rd_data),
    .rempty         (fifo_if.rempty),
    .ralmost_empty  (fifo_if.ralmost_empty),
    .rfill_count    (fifo_if.rfill_count),
    .underflow_error(fifo_if.underflow_error),
    .clr_overflow   (fifo_if.clr_overflow),
    .clr_underflow  (fifo_if.clr_underflow)
  );

  // UVM config_db
  initial begin
    uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::set(
      null,"uvm_test_top.env.wr_agent.wr_driver",  "vif",fifo_if);
    uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::set(
      null,"uvm_test_top.env.wr_agent.wr_monitor", "vif",fifo_if);
    uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::set(
      null,"uvm_test_top.env.rd_agent.rd_driver",  "vif",fifo_if);
    uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::set(
      null,"uvm_test_top.env.rd_agent.rd_monitor", "vif",fifo_if);
    uvm_config_db #(real)::set(
      null,"uvm_test_top.env.coverage","wclk_freq_mhz",1000.0/wclk_period);
    uvm_config_db #(real)::set(
      null,"uvm_test_top.env.coverage","rclk_freq_mhz",1000.0/rclk_period);
    run_test();
  end

  // Timeout
  initial begin
    #5_000_000;
    `uvm_fatal("TB_TOP","SIMULATION TIMEOUT!")
  end

  // Run test


endmodule : tb_top
