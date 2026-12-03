class async_fifo_base_test #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends uvm_test;
    `uvm_component_param_utils(
      async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    async_fifo_env #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES) env;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = async_fifo_env #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES)
              ::type_id::create("env",this);
    endfunction
    function void report_phase(uvm_phase phase);
      uvm_report_server svr = uvm_report_server::get_server();
      if (svr.get_severity_count(UVM_ERROR)>0 ||
          svr.get_severity_count(UVM_FATAL)>0)
        `uvm_info("TEST","*** TEST FAILED ***",UVM_NONE)
      else
        `uvm_info("TEST","*** TEST PASSED ***",UVM_NONE)
    endfunction
  endclass : async_fifo_base_test

class smoke_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(smoke_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="smoke_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      smoke_wr_seq #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      smoke_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("SMOKE","===== SMOKE TEST START =====",UVM_NONE)
      wr_seq=smoke_wr_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=smoke_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #1000ns;
      `uvm_info("SMOKE","===== SMOKE TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : smoke_test_base

class random_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(random_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="random_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      random_wr_seq #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      random_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("RAND","===== RANDOM TEST START =====",UVM_NONE)
      wr_seq=random_wr_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=random_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #2000ns;
      `uvm_info("RAND","===== RANDOM TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : random_test_base

class burst_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(burst_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="burst_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      burst_write_seq #(DATA_WIDTH,FIFO_DEPTH) bwr;
      burst_read_seq  #(DATA_WIDTH,FIFO_DEPTH) brd;
      phase.raise_objection(this);
      `uvm_info("BURST","===== BURST TEST START =====",UVM_NONE)
      bwr=burst_write_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("bwr");
      brd=burst_read_seq  #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("brd");
      fork
        bwr.start(env.wr_agent.wr_sequencer);
        brd.start(env.rd_agent.rd_sequencer);
      join
      #2000ns;
      `uvm_info("BURST","===== BURST TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : burst_test_base

class threshold_test_base #(
    parameter int DATA_WIDTH   = 32,
    parameter int FIFO_DEPTH   = 16,
    parameter int SYNC_STAGES  = 2,
    parameter int AF_THRESHOLD = 14,
    parameter int AE_THRESHOLD = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(threshold_test_base #(
      DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES,AF_THRESHOLD,AE_THRESHOLD))
    function new(string name="threshold_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      threshold_wr_seq #(DATA_WIDTH,FIFO_DEPTH,AF_THRESHOLD) wr_seq;
      threshold_rd_seq #(DATA_WIDTH,FIFO_DEPTH,AE_THRESHOLD) rd_seq;
      phase.raise_objection(this);
      `uvm_info("THRESH_TEST","===== THRESHOLD TEST START =====",UVM_NONE)
      wr_seq=threshold_wr_seq #(DATA_WIDTH,FIFO_DEPTH,AF_THRESHOLD)
               ::type_id::create("wr_seq");
      rd_seq=threshold_rd_seq #(DATA_WIDTH,FIFO_DEPTH,AE_THRESHOLD)
               ::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #2000ns;
      `uvm_info("THRESH_TEST","===== THRESHOLD TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : threshold_test_base

class simultaneous_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(simultaneous_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="simultaneous_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      simultaneous_wr_seq #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      simultaneous_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("SIM_TEST","===== SIMULTANEOUS TEST START =====",UVM_NONE)
      wr_seq=simultaneous_wr_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=simultaneous_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #2000ns;
      `uvm_info("SIM_TEST","===== SIMULTANEOUS TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : simultaneous_test_base

class reset_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(reset_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="reset_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      reset_wr_seq #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      reset_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("RST_TEST","===== RESET TEST START =====",UVM_NONE)
      wr_seq=reset_wr_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=reset_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #3000ns;
      `uvm_info("RST_TEST","===== RESET TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : reset_test_base

class overflow_underflow_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(
      overflow_underflow_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="overflow_underflow_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      overflow_wr_seq  #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      underflow_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("OVF_TEST","===== OVERFLOW/UNDERFLOW TEST START =====",UVM_NONE)
      wr_seq=overflow_wr_seq  #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=underflow_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #3000ns;
      `uvm_info("OVF_TEST","===== OVERFLOW/UNDERFLOW TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : overflow_underflow_test_base

class clock_ratio_test_base #(
    parameter int DATA_WIDTH  = 32,
    parameter int FIFO_DEPTH  = 16,
    parameter int SYNC_STAGES = 2
  ) extends async_fifo_base_test #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES);
    `uvm_component_param_utils(clock_ratio_test_base #(DATA_WIDTH,FIFO_DEPTH,SYNC_STAGES))
    function new(string name="clock_ratio_test_base", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      clock_ratio_wr_seq #(DATA_WIDTH,FIFO_DEPTH) wr_seq;
      clock_ratio_rd_seq #(DATA_WIDTH,FIFO_DEPTH) rd_seq;
      phase.raise_objection(this);
      `uvm_info("CLK_TEST","===== CLOCK RATIO TEST START =====",UVM_NONE)
      wr_seq=clock_ratio_wr_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("wr_seq");
      rd_seq=clock_ratio_rd_seq #(DATA_WIDTH,FIFO_DEPTH)::type_id::create("rd_seq");
      fork
        wr_seq.start(env.wr_agent.wr_sequencer);
        rd_seq.start(env.rd_agent.rd_sequencer);
      join
      #5000ns;
      `uvm_info("CLK_TEST","===== CLOCK RATIO TEST END =====",UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass : clock_ratio_test_base

class smoke_test extends smoke_test_base #(32,16,2);
  `uvm_component_utils(smoke_test)
  function new(string name="smoke_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class random_test extends random_test_base #(32,16,2);
  `uvm_component_utils(random_test)
  function new(string name="random_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class burst_test extends burst_test_base #(32,16,2);
  `uvm_component_utils(burst_test)
  function new(string name="burst_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class threshold_test extends threshold_test_base #(32,16,2,14,2);
  `uvm_component_utils(threshold_test)
  function new(string name="threshold_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class simultaneous_test extends simultaneous_test_base #(32,16,2);
  `uvm_component_utils(simultaneous_test)
  function new(string name="simultaneous_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class reset_test extends reset_test_base #(32,16,2);
  `uvm_component_utils(reset_test)
  function new(string name="reset_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class overflow_underflow_test extends overflow_underflow_test_base #(32,16,2);
  `uvm_component_utils(overflow_underflow_test)
  function new(string name="overflow_underflow_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass

class clock_ratio_test extends clock_ratio_test_base #(32,16,2);
  `uvm_component_utils(clock_ratio_test)
  function new(string name="clock_ratio_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction
endclass
