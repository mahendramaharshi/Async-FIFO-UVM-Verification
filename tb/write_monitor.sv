class write_monitor #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_monitor;
    `uvm_component_param_utils(write_monitor #(DATA_WIDTH, FIFO_DEPTH))
    virtual async_fifo_if #(DATA_WIDTH, FIFO_DEPTH) vif;
    uvm_analysis_port #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) wr_ap;
    function new(string name="write_monitor", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      wr_ap = new("wr_ap", this);
      if (!uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::get(
          this,"","vif",vif))
        `uvm_fatal("WR_MON","VIF not found!")
    endfunction
    task run_phase(uvm_phase phase);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      @(posedge vif.wrst_n);
      repeat(2) @(vif.wr_mon_cb);
      `uvm_info("WR_MON","Write monitor active",UVM_MEDIUM)
      forever begin
        @(vif.wr_mon_cb);
        if (vif.wr_mon_cb.wr_en === 1'b1) begin
          txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
                  ::type_id::create("wr_txn");
          txn.txn_type       = FIFO_WRITE;
          txn.wr_data        = vif.wr_mon_cb.wr_data;
          txn.wfull          = vif.wr_mon_cb.wfull;
          txn.walmost_full   = vif.wr_mon_cb.walmost_full;
          txn.overflow_error = vif.wr_mon_cb.overflow_error;
          txn.wr_time        = longint'($time);
          if (!txn.wfull)
            `uvm_info("WR_MON",$sformatf("WRITE: 0x%0h wfull=%b waf=%b",
              txn.wr_data,txn.wfull,txn.walmost_full),UVM_HIGH)
          else
            `uvm_warning("WR_MON",$sformatf("OVERFLOW: 0x%0h when full",
              txn.wr_data))
          wr_ap.write(txn);
        end
      end
    endtask
  endclass : write_monitor
