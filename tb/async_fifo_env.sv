class async_fifo_env #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends uvm_env;
    `uvm_component_param_utils(async_fifo_env #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    write_agent           #(DATA_WIDTH,FIFO_DEPTH)           wr_agent;
    read_agent            #(DATA_WIDTH,FIFO_DEPTH)           rd_agent;
    async_fifo_scoreboard #(DATA_WIDTH,FIFO_DEPTH)           scoreboard;
    async_fifo_coverage   #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES) coverage;
    function new(string name="async_fifo_env", uvm_component parent=null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      wr_agent   = write_agent  #(DATA_WIDTH,FIFO_DEPTH)
                     ::type_id::create("wr_agent",  this);
      rd_agent   = read_agent   #(DATA_WIDTH,FIFO_DEPTH)
                     ::type_id::create("rd_agent",  this);
      scoreboard = async_fifo_scoreboard #(DATA_WIDTH,FIFO_DEPTH)
                     ::type_id::create("scoreboard",this);
      coverage   = async_fifo_coverage #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES)
                     ::type_id::create("coverage",  this);
    endfunction
    function void connect_phase(uvm_phase phase);
      wr_agent.wr_ap.connect(scoreboard.wr_export);
      rd_agent.rd_ap.connect(scoreboard.rd_export);
      wr_agent.wr_ap.connect(coverage.wr_cov_export);
      rd_agent.rd_ap.connect(coverage.rd_cov_export);
    endfunction
  endclass : async_fifo_env
