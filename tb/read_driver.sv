class read_driver #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_driver #(async_fifo_transaction #(DATA_WIDTH, FIFO_DEPTH));
    `uvm_component_param_utils(read_driver #(DATA_WIDTH, FIFO_DEPTH))
    virtual async_fifo_if #(DATA_WIDTH, FIFO_DEPTH) vif;
    bit force_underflow = 0;
    function new(string name="read_driver", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::get(
          this,"","vif",vif))
        `uvm_fatal("RD_DRV","VIF not found!")
      void'(uvm_config_db #(bit)::get(this,"","force_underflow",force_underflow));
    endfunction
    task run_phase(uvm_phase phase);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      vif.rd_drv_cb.rrst_n       <= 1'b0;
      vif.rd_drv_cb.rd_en        <= 1'b0;
      vif.rd_drv_cb.clr_underflow <= 1'b0;
      repeat(8) @(vif.rd_drv_cb);
      vif.rd_drv_cb.rrst_n <= 1'b1;
      repeat(3) @(vif.rd_drv_cb);
      `uvm_info("RD_DRV","Read reset done",UVM_MEDIUM)
      forever begin
        seq_item_port.get_next_item(txn);
        case (txn.txn_type)
          FIFO_READ: begin
            repeat(txn.rd_idle_cycles) begin
              @(vif.rd_drv_cb); vif.rd_drv_cb.rd_en <= 1'b0;
            end
            if (!force_underflow)
              while (vif.rd_drv_cb.rempty === 1'b1) begin
                @(vif.rd_drv_cb); vif.rd_drv_cb.rd_en <= 1'b0;
              end
            @(vif.rd_drv_cb);
            vif.rd_drv_cb.rd_en <= 1'b1;
            txn.rempty        = vif.rd_drv_cb.rempty;
            txn.ralmost_empty = vif.rd_drv_cb.ralmost_empty;
            txn.rd_time       = longint'($time);
            @(vif.rd_drv_cb);
            vif.rd_drv_cb.rd_en <= 1'b0;
            txn.rd_data = vif.rd_drv_cb.rd_data;
            `uvm_info("RD_DRV",$sformatf("READ 0x%0h rempty=%b",
              txn.rd_data,txn.rempty),UVM_HIGH)
          end
          FIFO_RD_RESET: begin
            @(vif.rd_drv_cb); vif.rd_drv_cb.rd_en <= 1'b0;
            vif.rd_drv_cb.rrst_n <= 1'b0;
            repeat(5) @(vif.rd_drv_cb);
            vif.rd_drv_cb.rrst_n <= 1'b1;
            repeat(3) @(vif.rd_drv_cb);
            `uvm_info("RD_DRV","Mid-sim read reset done",UVM_MEDIUM)
          end
          default: begin
            @(vif.rd_drv_cb); vif.rd_drv_cb.rd_en <= 1'b0;
          end
        endcase
        seq_item_port.item_done();
      end
    endtask
  endclass : read_driver
