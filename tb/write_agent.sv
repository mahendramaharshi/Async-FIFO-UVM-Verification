class write_agent #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_agent;
    `uvm_component_param_utils(write_agent #(DATA_WIDTH, FIFO_DEPTH))
    uvm_sequencer #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) wr_sequencer;
    write_driver  #(DATA_WIDTH,FIFO_DEPTH) wr_driver;
    write_monitor #(DATA_WIDTH,FIFO_DEPTH) wr_monitor;
    uvm_analysis_port #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) wr_ap;
    function new(string name="write_agent", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      wr_monitor = write_monitor #(DATA_WIDTH,FIFO_DEPTH)
                     ::type_id::create("wr_monitor",this);
      wr_ap = new("wr_ap",this);
      if (get_is_active() == UVM_ACTIVE) begin
        wr_sequencer = uvm_sequencer #(
          async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH))
          ::type_id::create("wr_sequencer",this);
        wr_driver = write_driver #(DATA_WIDTH,FIFO_DEPTH)
                      ::type_id::create("wr_driver",this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      if (get_is_active()==UVM_ACTIVE)
        wr_driver.seq_item_port.connect(wr_sequencer.seq_item_export);
      wr_monitor.wr_ap.connect(wr_ap);
    endfunction
  endclass : write_agent
