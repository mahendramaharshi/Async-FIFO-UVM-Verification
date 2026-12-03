class write_driver #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_driver #(async_fifo_transaction #(DATA_WIDTH, FIFO_DEPTH));
    `uvm_component_param_utils(write_driver #(DATA_WIDTH, FIFO_DEPTH))
    // Use string-based VIF to avoid parameterized vif in package scope
    // VIF stored as uvm_object and retrieved in build_phase
    virtual interface async_fifo_if #(DATA_WIDTH, FIFO_DEPTH) vif;
    bit force_overflow = 0;
    function new(string name="write_driver", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db #(virtual async_fifo_if #(DATA_WIDTH,FIFO_DEPTH))::get(
          this, "", "vif", vif))
        `uvm_fatal("WR_DRV","VIF not found in config_db!")
      void'(uvm_config_db #(bit)::get(this,"","force_overflow",force_overflow));
    endfunction
    task run_phase(uvm_phase phase);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      // Reset sequence
      vif.wr_drv_cb.wrst_n     <= 1'b0;
      vif.wr_drv_cb.wr_en      <= 1'b0;
      vif.wr_drv_cb.wr_data    <= '0;
      vif.wr_drv_cb.clr_overflow <= 1'b0;
      repeat(8) @(vif.wr_drv_cb);
      vif.wr_drv_cb.wrst_n <= 1'b1;
      repeat(3) @(vif.wr_drv_cb);
      `uvm_info("WR_DRV","Write reset done",UVM_MEDIUM)
      forever begin
        seq_item_port.get_next_item(txn);
        case (txn.txn_type)
          FIFO_WRITE: begin
            repeat(txn.wr_idle_cycles) begin
              @(vif.wr_drv_cb); vif.wr_drv_cb.wr_en <= 1'b0;
            end
            if (!force_overflow)
              while (vif.wr_drv_cb.wfull === 1'b1) begin
                @(vif.wr_drv_cb); vif.wr_drv_cb.wr_en <= 1'b0;
              end
            @(vif.wr_drv_cb);
            vif.wr_drv_cb.wr_en   <= 1'b1;
            vif.wr_drv_cb.wr_data <= txn.wr_data;
            txn.wfull        = vif.wr_drv_cb.wfull;
            txn.walmost_full = vif.wr_drv_cb.walmost_full;
            txn.wr_time      = longint'($time);
            `uvm_info("WR_DRV",$sformatf("WRITE 0x%0h wfull=%b",
              txn.wr_data,txn.wfull),UVM_HIGH)
            @(vif.wr_drv_cb); vif.wr_drv_cb.wr_en <= 1'b0;
          end
          FIFO_WR_RESET: begin
            @(vif.wr_drv_cb); vif.wr_drv_cb.wr_en <= 1'b0;
            vif.wr_drv_cb.wrst_n <= 1'b0;
            repeat(5) @(vif.wr_drv_cb);
            vif.wr_drv_cb.wrst_n <= 1'b1;
            repeat(3) @(vif.wr_drv_cb);
            `uvm_info("WR_DRV","Mid-sim write reset done",UVM_MEDIUM)
          end
          default: begin
            @(vif.wr_drv_cb); vif.wr_drv_cb.wr_en <= 1'b0;
          end
        endcase
        seq_item_port.item_done();
      end
    endtask
  endclass : write_driver
