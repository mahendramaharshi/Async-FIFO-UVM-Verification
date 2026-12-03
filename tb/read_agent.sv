class read_agent #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_agent;
    `uvm_component_param_utils(read_agent #(DATA_WIDTH, FIFO_DEPTH))
    uvm_sequencer #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) rd_sequencer;
    read_driver   #(DATA_WIDTH,FIFO_DEPTH) rd_driver;
    read_monitor  #(DATA_WIDTH,FIFO_DEPTH) rd_monitor;
    uvm_analysis_port #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)) rd_ap;
    function new(string name="read_agent", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      rd_monitor = read_monitor #(DATA_WIDTH,FIFO_DEPTH)
                     ::type_id::create("rd_monitor",this);
      rd_ap = new("rd_ap",this);
      if (get_is_active()==UVM_ACTIVE) begin
        rd_sequencer = uvm_sequencer #(
          async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH))
          ::type_id::create("rd_sequencer",this);
        rd_driver = read_driver #(DATA_WIDTH,FIFO_DEPTH)
                      ::type_id::create("rd_driver",this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      if (get_is_active()==UVM_ACTIVE)
        rd_driver.seq_item_port.connect(rd_sequencer.seq_item_export);
      rd_monitor.rd_ap.connect(rd_ap);
    endfunction
  endclass : read_agent
