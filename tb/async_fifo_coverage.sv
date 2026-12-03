class async_fifo_coverage #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends uvm_component;
    `uvm_component_param_utils(async_fifo_coverage #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    uvm_analysis_imp_wr_cov #(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH),
      async_fifo_coverage    #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES)
    ) wr_cov_export;
    uvm_analysis_imp_rd_cov #(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH),
      async_fifo_coverage    #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES)
    ) rd_cov_export;
    real wclk_freq_mhz = 100.0;
    real rclk_freq_mhz = 100.0;
    real clk_ratio     = 1.0;
    bit cov_wfull, cov_walmost_full, cov_rempty, cov_ralmost_empty;
    bit cov_overflow_err, cov_underflow_err;
    covergroup cg_write_flags;
      cp_wfull: coverpoint cov_wfull {
        bins lo={0}; bins hi={1}; bins rise=(0=>1); bins fall=(1=>0);
      }
      cp_waf: coverpoint cov_walmost_full {
        bins lo={0}; bins hi={1}; bins rise=(0=>1); bins fall=(1=>0);
      }
      cp_ovf: coverpoint cov_overflow_err { bins no={0}; bins yes={1}; }
      cx: cross cp_wfull, cp_waf;
    endgroup
    covergroup cg_read_flags;
      cp_rempty: coverpoint cov_rempty {
        bins lo={0}; bins hi={1}; bins rise=(0=>1); bins fall=(1=>0);
      }
      cp_raef: coverpoint cov_ralmost_empty {
        bins lo={0}; bins hi={1}; bins rise=(0=>1); bins fall=(1=>0);
      }
      cp_udf: coverpoint cov_underflow_err { bins no={0}; bins yes={1}; }
      cx: cross cp_rempty, cp_raef;
    endgroup
    function new(string name="async_fifo_coverage", uvm_component parent=null);
      super.new(name, parent);
      cg_write_flags = new();
      cg_read_flags  = new();
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      wr_cov_export = new("wr_cov_export",this);
      rd_cov_export = new("rd_cov_export",this);
      void'(uvm_config_db#(real)::get(this,"","wclk_freq_mhz",wclk_freq_mhz));
      void'(uvm_config_db#(real)::get(this,"","rclk_freq_mhz",rclk_freq_mhz));
      clk_ratio = wclk_freq_mhz / rclk_freq_mhz;
    endfunction
    function void write_wr_cov(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn
    );
      cov_wfull        = txn.wfull;
      cov_walmost_full = txn.walmost_full;
      cov_overflow_err = txn.overflow_error;
      cg_write_flags.sample();
    endfunction
    function void write_rd_cov(
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn
    );
      cov_rempty        = txn.rempty;
      cov_ralmost_empty = txn.ralmost_empty;
      cov_underflow_err = txn.underflow_error;
      cg_read_flags.sample();
    endfunction
    function void report_phase(uvm_phase phase);
      `uvm_info("COV","============================================",UVM_NONE)
      `uvm_info("COV","           COVERAGE REPORT                 ",UVM_NONE)
      `uvm_info("COV","============================================",UVM_NONE)
      `uvm_info("COV",$sformatf("  Write Flags : %0.2f%%",
        cg_write_flags.get_coverage()),UVM_NONE)
      `uvm_info("COV",$sformatf("  Read Flags  : %0.2f%%",
        cg_read_flags.get_coverage()), UVM_NONE)
      `uvm_info("COV","============================================",UVM_NONE)
    endfunction
  endclass : async_fifo_coverage
