`timescale 1ns/1ps
module async_fifo #(
  parameter int DATA_WIDTH = async_fifo_pkg::DEFAULT_DATA_WIDTH,
  parameter int FIFO_DEPTH = async_fifo_pkg::DEFAULT_FIFO_DEPTH,
  parameter int SYNC_STAGES = async_fifo_pkg::DEFAULT_SYNC_STAGES,
  parameter int AF_THRESHOLD = FIFO_DEPTH-2,
  parameter int AE_THRESHOLD = 2,
  parameter bit FWFT_MODE = 0,
  parameter bit USE_LIBRARY_SYNC = 0,
  parameter string SYNC_CELL_NAME = "SDFFRS"
)(
  input logic wclk, wrst_n, wr_en,
  input logic [DATA_WIDTH-1:0] wr_data,
  output logic wfull, walmost_full,
  output logic [$clog2(FIFO_DEPTH):0] wfill_count,
  output logic overflow_error,
  input logic rclk, rrst_n, rd_en,
  output logic [DATA_WIDTH-1:0] rd_data,
  output logic rempty, ralmost_empty,
  output logic [$clog2(FIFO_DEPTH):0] rfill_count,
  output logic underflow_error,
  input logic clr_overflow, clr_underflow
);
  localparam int AW = $clog2(FIFO_DEPTH);
  localparam int PW = AW+1;
  logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];
  logic [PW-1:0] wbin, rbin, wgray, rgray;
  logic [PW-1:0] wbin_next, rbin_next, wgray_next, rgray_next;
  (* ASYNC_REG = "TRUE" *) logic [PW-1:0] rgray_sync [0:SYNC_STAGES-1];
  (* ASYNC_REG = "TRUE" *) logic [PW-1:0] wgray_sync [0:SYNC_STAGES-1];
  logic waccept, raccept;
  logic [DATA_WIDTH-1:0] rd_reg;
  localparam logic [PW-1:0] FULL_MASK = ({{(PW-1){1'b0}},1'b1} << (PW-1)) | ({{(PW-1){1'b0}},1'b1} << (PW-2));

  function automatic logic [PW-1:0] bin2gray(input logic [PW-1:0] b);
    return b ^ (b >> 1);
  endfunction
  function automatic logic [PW-1:0] gray2bin(input logic [PW-1:0] g);
    logic [PW-1:0] b;
    b[PW-1] = g[PW-1];
    for (int i=PW-2; i>=0; i--) b[i] = b[i+1] ^ g[i];
    return b;
  endfunction

  // Parameter checks (simulation only).
  // synthesis translate_off
  initial begin
    if (DATA_WIDTH < 1 || FIFO_DEPTH < 2 || (FIFO_DEPTH & (FIFO_DEPTH-1)) != 0)
      $fatal(1,"FIFO requires positive data width and power-of-two depth >= 2");
    if (SYNC_STAGES < 2 || AF_THRESHOLD < 0 || AF_THRESHOLD > FIFO_DEPTH || AE_THRESHOLD < 0 || AE_THRESHOLD > FIFO_DEPTH)
      $fatal(1,"Invalid synchronizer stages or thresholds");
    if (USE_LIBRARY_SYNC) $fatal(1,"Library synchronizer not supplied: %s", SYNC_CELL_NAME);
  end
  // synthesis translate_on

  assign waccept = wr_en && !wfull && wrst_n;
  assign raccept = rd_en && !rempty && rrst_n;
  assign wbin_next = wbin + PW'(waccept);
  assign rbin_next = rbin + PW'(raccept);
  assign wgray_next = bin2gray(wbin_next);
  assign rgray_next = bin2gray(rbin_next);

  // Cross only registered Gray pointers, never binary pointers.
  always_ff @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
      for (int i=0; i<SYNC_STAGES; i++) rgray_sync[i] <= '0;
    end else begin
      rgray_sync[0] <= rgray;
      for (int i=1; i<SYNC_STAGES; i++) rgray_sync[i] <= rgray_sync[i-1];
    end
  end
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
      for (int i=0; i<SYNC_STAGES; i++) wgray_sync[i] <= '0;
    end else begin
      wgray_sync[0] <= wgray;
      for (int i=1; i<SYNC_STAGES; i++) wgray_sync[i] <= wgray_sync[i-1];
    end
  end

  // Local pointers and conservative registered full/empty flags.
  always_ff @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
      wbin <= '0; wgray <= '0; wfull <= 1'b0;
    end else begin
      wbin <= wbin_next; wgray <= wgray_next;
      wfull <= (wgray_next == (rgray_sync[SYNC_STAGES-1] ^ FULL_MASK));
    end
  end
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
      rbin <= '0; rgray <= '0; rempty <= 1'b1;
    end else begin
      rbin <= rbin_next; rgray <= rgray_next;
      rempty <= (rgray_next == wgray_sync[SYNC_STAGES-1]);
    end
  end

  // Dual-clock storage; memory contents need not be reset.
  always_ff @(posedge wclk)
    if (waccept) mem[wbin[AW-1:0]] <= wr_data;
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) rd_reg <= '0;
    else if (raccept) rd_reg <= mem[rbin[AW-1:0]];
  end
  generate
    if (FWFT_MODE) begin : g_fwft
      assign rd_data = rempty ? '0 : mem[rbin[AW-1:0]];
    end else begin : g_registered
      assign rd_data = rd_reg;
    end
  endgenerate

  // Domain-local occupancy estimates, registered using the same
  // synchronized pointer sample as the corresponding full/empty flag.
  always_ff @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) wfill_count <= '0;
    else wfill_count <= wbin_next - gray2bin(rgray_sync[SYNC_STAGES-1]);
  end
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) rfill_count <= '0;
    else rfill_count <= gray2bin(wgray_sync[SYNC_STAGES-1]) - rbin_next;
  end
  assign walmost_full = (wfill_count >= PW'(AF_THRESHOLD));
  assign ralmost_empty = (rfill_count <= PW'(AE_THRESHOLD));

  // Sticky errors: a new illegal request takes priority over clear.
  always_ff @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) overflow_error <= 1'b0;
    else if (wr_en && wfull) overflow_error <= 1'b1;
    else if (clr_overflow) overflow_error <= 1'b0;
  end
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) underflow_error <= 1'b0;
    else if (rd_en && rempty) underflow_error <= 1'b1;
    else if (clr_underflow) underflow_error <= 1'b0;
  end
endmodule
