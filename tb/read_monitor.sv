class read_monitor #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_monitor;
    `uvm_component_param_utils(read_monitor #(DATA_WIDTH, FIFO_DEPTH))
    virtual async_fifo_if #(DATA_WIDTH, FIFO_DEPTH) vif;
    uvm_analysis_port #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) rd_ap;
    function new(string name="read_monitor", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      rd_ap = new("rd_ap",this);
      if (!uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::get(
          this,"","vif",vif))
        `uvm_fatal("RD_MON","VIF not found!")
    endfunction
    task run_phase(uvm_phase phase);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      @(posedge vif.rrst_n);
      repeat(2) @(vif.rd_mon_cb);
      `uvm_info("RD_MON","Read monitor active",UVM_MEDIUM)
      forever begin
        @(vif.rd_mon_cb);
        if (vif.rd_mon_cb.rd_en === 1'b1) begin
          txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
                  ::type_id::create("rd_txn");
          txn.txn_type        = FIFO_READ;
          txn.rempty          = vif.rd_mon_cb.rempty;
          txn.ralmost_empty   = vif.rd_mon_cb.ralmost_empty;
          txn.underflow_error = vif.rd_mon_cb.underflow_error;
          txn.rd_time         = longint'($time);
          if (!txn.rempty) begin
            @(vif.rd_mon_cb);
            txn.rd_data = vif.rd_mon_cb.rd_data;
            `uvm_info("RD_MON",$sformatf("READ: 0x%0h rempty=%b raef=%b",
              txn.rd_data,txn.rempty,txn.ralmost_empty),UVM_HIGH)
          end else
            `uvm_warning("RD_MON","UNDERFLOW: rd_en while rempty=1")
          rd_ap.write(txn);
        end
      end
    endtask
  endclass : read_monitor
