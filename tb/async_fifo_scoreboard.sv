class async_fifo_scoreboard #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_scoreboard;
    `uvm_component_param_utils(async_fifo_scoreboard #(DATA_WIDTH,FIFO_DEPTH))
    uvm_analysis_imp_wr #(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH),
      async_fifo_scoreboard  #(DATA_WIDTH,FIFO_DEPTH)
    ) wr_export;
    uvm_analysis_imp_rd #(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH),
      async_fifo_scoreboard  #(DATA_WIDTH,FIFO_DEPTH)
    ) rd_export;
    logic [DATA_WIDTH-1:0] shadow_q[$];
    int unsigned num_writes, num_reads, num_matches, num_mismatches, num_overflows, num_underflows;
    function new(string name="async_fifo_scoreboard", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      wr_export = new("wr_export",this);
      rd_export = new("rd_export",this);
    endfunction
    function void write_wr(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn
    );
      if (txn.txn_type != FIFO_WRITE) return;
      if (!txn.wfull) begin
        shadow_q.push_back(txn.wr_data); num_writes++;
        `uvm_info("SB",$sformatf("[WR] 0x%0h depth=%0d",
          txn.wr_data,shadow_q.size()),UVM_HIGH)
        if (shadow_q.size() > FIFO_DEPTH)
          `uvm_error("SB","Shadow FIFO overflow!")
      end else begin
        num_overflows++;
        `uvm_info("SB",$sformatf("[OVF] 0x%0h discarded",txn.wr_data),UVM_MEDIUM)
      end
    endfunction
    function void write_rd(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn
    );
      logic [DATA_WIDTH-1:0] exp;
      if (txn.txn_type != FIFO_READ) return;
      if (!txn.rempty) begin
        num_reads++;
        if (shadow_q.size()==0) begin
          `uvm_error("SB",$sformatf("[RD] Shadow empty! DUT=0x%0h",txn.rd_data))
          num_mismatches++; return;
        end
        exp = shadow_q.pop_front();
        if (txn.rd_data === exp) begin
          num_matches++;
          `uvm_info("SB",$sformatf("[MATCH] 0x%0h==0x%0h remain=%0d",
            txn.rd_data,exp,shadow_q.size()),UVM_HIGH)
        end else begin
          num_mismatches++;
          `uvm_error("SB",$sformatf("[MISMATCH] got=0x%0h exp=0x%0h",
            txn.rd_data,exp))
        end
      end else
        num_underflows++;
    endfunction
    function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      `uvm_info("SB","============================================",UVM_NONE)
      `uvm_info("SB","       SCOREBOARD REPORT                   ",UVM_NONE)
      `uvm_info("SB","============================================",UVM_NONE)
      `uvm_info("SB",$sformatf("  Writes     : %0d",num_writes),    UVM_NONE)
      `uvm_info("SB",$sformatf("  Reads      : %0d",num_reads),     UVM_NONE)
      `uvm_info("SB",$sformatf("  MATCHES    : %0d",num_matches),   UVM_NONE)
      `uvm_info("SB",$sformatf("  MISMATCHES : %0d",num_mismatches),UVM_NONE)
      `uvm_info("SB",$sformatf("  Overflows  : %0d",num_overflows), UVM_NONE)
      `uvm_info("SB",$sformatf("  Underflows : %0d",num_underflows),UVM_NONE)
      `uvm_info("SB",$sformatf("  ShadowLeft : %0d",shadow_q.size()),UVM_NONE)
      `uvm_info("SB","============================================",UVM_NONE)
      if (num_mismatches>0)
        `uvm_error("SB",$sformatf("FAIL: %0d mismatches!",num_mismatches))
      else
        `uvm_info("SB","DATA INTEGRITY: PASS — 0 mismatches",UVM_NONE)
    endfunction
  endclass : async_fifo_scoreboard
