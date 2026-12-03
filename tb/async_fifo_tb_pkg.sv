`timescale 1ns/1ps
`include "uvm_macros.svh"
package async_fifo_tb_pkg;

  import uvm_pkg::*;

  //--------------------------------------------------------------------------
  // Parameters
  //--------------------------------------------------------------------------
  parameter int TB_DATA_WIDTH   = 32;
  parameter int TB_FIFO_DEPTH   = 16;
  parameter int TB_SYNC_STAGES  = 2;
  parameter int TB_AF_THRESHOLD = 14;
  parameter int TB_AE_THRESHOLD = 2;

  //--------------------------------------------------------------------------
  // Enum — INSIDE package, declared first before any class
  //--------------------------------------------------------------------------
  typedef enum logic [1:0] {
    FIFO_WRITE    = 2'b00,
    FIFO_READ     = 2'b01,
    FIFO_WR_RESET = 2'b10,
    FIFO_RD_RESET = 2'b11
  } txn_type_e;

  //--------------------------------------------------------------------------
  // Analysis imp suffixes — declared after enum, before any class
  //--------------------------------------------------------------------------
  `uvm_analysis_imp_decl(_wr)
  `uvm_analysis_imp_decl(_rd)
  `uvm_analysis_imp_decl(_wr_cov)
  `uvm_analysis_imp_decl(_rd_cov)


  `include "async_fifo_transaction.sv"
  `include "write_driver.sv"
  `include "write_monitor.sv"
  `include "write_agent.sv"
  `include "read_driver.sv"
  `include "read_monitor.sv"
  `include "read_agent.sv"
  `include "async_fifo_scoreboard.sv"
  `include "async_fifo_coverage.sv"
  `include "async_fifo_env.sv"
  `include "async_fifo_sequences.sv"
  `include "async_fifo_tests.sv"
endpackage
