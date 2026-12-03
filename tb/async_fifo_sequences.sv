class wr_base_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_sequence #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH));
    `uvm_object_param_utils(wr_base_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="wr_base_seq"); super.new(name); endfunction
    task send_write(logic [DATA_WIDTH-1:0] data, int idle=0);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
              ::type_id::create("txn");
      start_item(txn);
      txn.txn_type=FIFO_WRITE; txn.wr_data=data; txn.wr_idle_cycles=idle;
      finish_item(txn);
    endtask
    task send_n_writes(int n);
      repeat(n) begin
        async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
        txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
                ::type_id::create("txn");
        start_item(txn);
        if (!txn.randomize() with {txn_type==FIFO_WRITE;})
          `uvm_error("WR_SEQ","Rand failed")
        finish_item(txn);
      end
    endtask
  endclass

class rd_base_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends uvm_sequence #(async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH));
    `uvm_object_param_utils(rd_base_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="rd_base_seq"); super.new(name); endfunction
    task send_read(int idle=0);
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
              ::type_id::create("txn");
      start_item(txn);
      txn.txn_type=FIFO_READ; txn.rd_idle_cycles=idle;
      finish_item(txn);
    endtask
    task send_n_reads(int n);
      repeat(n) begin
        async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
        txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
                ::type_id::create("txn");
        start_item(txn);
        if (!txn.randomize() with {txn_type==FIFO_READ;})
          `uvm_error("RD_SEQ","Rand failed")
        finish_item(txn);
      end
    endtask
  endclass

class smoke_wr_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(smoke_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = FIFO_DEPTH/2;
    function new(string name="smoke_wr_seq"); super.new(name); endfunction
    task body();
      `uvm_info("SMOKE_WR",$sformatf("Writing %0d items",num),UVM_MEDIUM)
      for (int i=0;i<num;i++) send_write(32'hA000_0000|i,0);
      `uvm_info("SMOKE_WR","Done",UVM_MEDIUM)
    endtask
  endclass

class smoke_rd_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(smoke_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = FIFO_DEPTH/2;
    function new(string name="smoke_rd_seq"); super.new(name); endfunction
    task body();
      #500ns;
      `uvm_info("SMOKE_RD",$sformatf("Reading %0d items",num),UVM_MEDIUM)
      send_n_reads(num);
      `uvm_info("SMOKE_RD","Done",UVM_MEDIUM)
    endtask
  endclass

class random_wr_seq #(parameter int DATA_WIDTH=32,parameter int FIFO_DEPTH=16)
    extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(random_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num=100;
    function new(string name="random_wr_seq"); super.new(name); endfunction
    task body(); send_n_writes(num); endtask
  endclass

class random_rd_seq #(parameter int DATA_WIDTH=32,parameter int FIFO_DEPTH=16)
    extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(random_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num=100;
    function new(string name="random_rd_seq"); super.new(name); endfunction
    task body(); #200ns; send_n_reads(num); endtask
  endclass

class burst_write_seq #(parameter int DATA_WIDTH=32,parameter int FIFO_DEPTH=16)
    extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(burst_write_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="burst_write_seq"); super.new(name); endfunction
    task body();
      for (int i=0;i<FIFO_DEPTH+4;i++)
        send_write($urandom_range(0,{DATA_WIDTH{1'b1}}),0);
    endtask
  endclass

class burst_read_seq #(parameter int DATA_WIDTH=32,parameter int FIFO_DEPTH=16)
    extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(burst_read_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="burst_read_seq"); super.new(name); endfunction
    task body();
      #500ns;
      for (int i=0;i<FIFO_DEPTH+4;i++) send_read(0);
    endtask
  endclass

class threshold_wr_seq #(
    parameter int DATA_WIDTH   = 32,
    parameter int FIFO_DEPTH   = 16,
    parameter int AF_THRESHOLD = 14
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(threshold_wr_seq #(DATA_WIDTH,FIFO_DEPTH,AF_THRESHOLD))
    function new(string name="threshold_wr_seq"); super.new(name); endfunction
    task body();
      `uvm_info("THRESH_WR","Threshold write: filling to AF",UVM_MEDIUM)
      // Fill to just below threshold - walmost_full should be 0
      for (int i=0; i<AF_THRESHOLD-1; i++)
        send_write(32'hAAAA_0000|i, 1);
      // One more - walmost_full should assert now
      send_write(32'hDEAD_BEEF, 0);
      // Fill to full
      for (int i=0; i<FIFO_DEPTH-AF_THRESHOLD; i++)
        send_write(32'hBEEF_0000|i, 0);
      `uvm_info("THRESH_WR","Threshold write done",UVM_MEDIUM)
    endtask
  endclass

class threshold_rd_seq #(
    parameter int DATA_WIDTH   = 32,
    parameter int FIFO_DEPTH   = 16,
    parameter int AE_THRESHOLD = 2
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(threshold_rd_seq #(DATA_WIDTH,FIFO_DEPTH,AE_THRESHOLD))
    function new(string name="threshold_rd_seq"); super.new(name); endfunction
    task body();
      #800ns; // wait for writes + CDC
      `uvm_info("THRESH_RD","Threshold read: draining to AE",UVM_MEDIUM)
      // Read until AE_THRESHOLD remaining
      for (int i=0; i<FIFO_DEPTH-AE_THRESHOLD; i++)
        send_read(1);
      // Read remaining - ralmost_empty should assert
      for (int i=0; i<AE_THRESHOLD; i++)
        send_read(0);
      `uvm_info("THRESH_RD","Threshold read done",UVM_MEDIUM)
    endtask
  endclass

class simultaneous_wr_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(simultaneous_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = 50;
    function new(string name="simultaneous_wr_seq"); super.new(name); endfunction
    task body();
      `uvm_info("SIM_WR","Simultaneous write start",UVM_MEDIUM)
      // Fill half first so reads can start immediately
      for (int i=0; i<FIFO_DEPTH/2; i++)
        send_write(32'hC0DE_0000|i, 0);
      // Then match read rate - 1 write per cycle
      for (int i=0; i<num; i++)
        send_write($urandom_range(0,32'hFFFFFFFF), 1);
      `uvm_info("SIM_WR","Simultaneous write done",UVM_MEDIUM)
    endtask
  endclass

class simultaneous_rd_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(simultaneous_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = 50;
    function new(string name="simultaneous_rd_seq"); super.new(name); endfunction
    task body();
      #200ns; // let some writes happen first
      `uvm_info("SIM_RD","Simultaneous read start",UVM_MEDIUM)
      for (int i=0; i<FIFO_DEPTH/2+num; i++)
        send_read(1); // match write rate
      `uvm_info("SIM_RD","Simultaneous read done",UVM_MEDIUM)
    endtask
  endclass

class reset_wr_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(reset_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="reset_wr_seq"); super.new(name); endfunction
    task body();
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      `uvm_info("RESET_WR","Writing then applying mid-transfer reset",UVM_MEDIUM)
      // Write several items
      for (int i=0; i<FIFO_DEPTH/2; i++)
        send_write(32'hFACE_0000|i, 0);
      // Apply write domain reset
      txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
              ::type_id::create("rst_txn");
      start_item(txn);
      txn.txn_type = FIFO_WR_RESET;
      finish_item(txn);
      `uvm_info("RESET_WR","Reset applied - resuming writes",UVM_MEDIUM)
      // Resume after reset - should start from 0
      for (int i=0; i<4; i++)
        send_write(32'h1234_0000|i, 2);
      `uvm_info("RESET_WR","Reset write seq done",UVM_MEDIUM)
    endtask
  endclass

class reset_rd_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(reset_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="reset_rd_seq"); super.new(name); endfunction
    task body();
      async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH) txn;
      #300ns;
      `uvm_info("RESET_RD","Read domain reset sequence",UVM_MEDIUM)
      send_n_reads(4);
      // Apply read domain reset
      txn = async_fifo_transaction #(DATA_WIDTH,FIFO_DEPTH)
              ::type_id::create("rst_txn");
      start_item(txn);
      txn.txn_type = FIFO_RD_RESET;
      finish_item(txn);
      `uvm_info("RESET_RD","Read reset applied - resuming",UVM_MEDIUM)
      #100ns;
      send_n_reads(4);
      `uvm_info("RESET_RD","Reset read seq done",UVM_MEDIUM)
    endtask
  endclass

class overflow_wr_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(overflow_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="overflow_wr_seq"); super.new(name); endfunction
    task body();
      `uvm_info("OVF_WR","Overflow test: fill then over-write",UVM_MEDIUM)
      // Fill FIFO completely with known data
      for (int i=0; i<FIFO_DEPTH; i++)
        send_write(32'hABCD_0000|i, 0);
      // Attempt 4 more writes - should be ignored, overflow_error asserts
      for (int i=0; i<4; i++)
        send_write(32'hBAD0_0000|i, 0);
      `uvm_info("OVF_WR","Overflow writes done",UVM_MEDIUM)
    endtask
  endclass

class underflow_rd_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(underflow_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    function new(string name="underflow_rd_seq"); super.new(name); endfunction
    task body();
      #600ns; // wait for FIFO to be written
      `uvm_info("UDF_RD","Underflow test: drain then over-read",UVM_MEDIUM)
      // Drain all valid data
      for (int i=0; i<FIFO_DEPTH; i++)
        send_read(0);
      // Attempt 4 more reads when empty - should be ignored, underflow_error asserts
      for (int i=0; i<4; i++)
        send_read(0);
      `uvm_info("UDF_RD","Underflow reads done",UVM_MEDIUM)
    endtask
  endclass

class clock_ratio_wr_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends wr_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(clock_ratio_wr_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = 200;
    function new(string name="clock_ratio_wr_seq"); super.new(name); endfunction
    task body();
      `uvm_info("CLK_WR","Clock ratio write seq start",UVM_MEDIUM)
      send_n_writes(num);
      `uvm_info("CLK_WR","Clock ratio write seq done",UVM_MEDIUM)
    endtask
  endclass

class clock_ratio_rd_seq #(
    parameter int DATA_WIDTH = 32,
    parameter int FIFO_DEPTH = 16
  ) extends rd_base_seq #(DATA_WIDTH,FIFO_DEPTH);
    `uvm_object_param_utils(clock_ratio_rd_seq #(DATA_WIDTH,FIFO_DEPTH))
    int num = 200;
    function new(string name="clock_ratio_rd_seq"); super.new(name); endfunction
    task body();
      #200ns;
      `uvm_info("CLK_RD","Clock ratio read seq start",UVM_MEDIUM)
      send_n_reads(num);
      `uvm_info("CLK_RD","Clock ratio read seq done",UVM_MEDIUM)
    endtask
  endclass
